import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/ads/ads_controller.dart';
import 'core/config/iap_config.dart';
import 'core/notifications/reminder_service.dart';
import 'core/premium/pro_controller.dart';
import 'core/store/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initial = await loadInitialState();
  try {
    final p = await SharedPreferences.getInstance();
    proCachedAtLaunch = p.getBool('pro_cached_ads') ?? false;
    await loadRewardedBonus();
  } catch (e) {
    debugPrint('Pro cache read failed: $e');
  }
  try {
    await Future.wait(
      ['en', 'ar', 'tr', 'es', 'de', 'fr', 'pt'].map(initializeDateFormatting),
    );
  } catch (e) {
    debugPrint('Date locale init failed: $e');
  }
  try {
    await ReminderService.instance.init();
  } catch (e) {
    debugPrint('Reminder init failed: $e');
  }

  final container = ProviderContainer(
    overrides: [initialStateProvider.overrideWithValue(initial)],
  );
  if (IAPConfig.paymentsEnabled) {
    // Warm the Pro controller, then start ads only for non-Pro users.
    container.read(proProvider);
    container.listen(proProvider, (_, pro) {
      if (pro.ready) {
        SharedPreferences.getInstance()
            .then((p) => p.setBool('pro_cached_ads', pro.isPro))
            .catchError((_) => false);
      }
      AdsController.instance.ensureStarted(isPro: adsSuppressedFor(pro));
    }, fireImmediately: true);
  }
  runApp(
    UncontrolledProviderScope(container: container, child: const InvoiceApp()),
  );
}
