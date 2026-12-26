import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:invoice/core/store/app_store.dart';
import 'package:invoice/core/theme/app_theme.dart';
import 'package:invoice/features/clients/clients_page.dart';
import 'package:invoice/features/documents/document_detail_page.dart';
import 'package:invoice/features/documents/documents_page.dart';
import 'package:invoice/features/home/home_page.dart';
import 'package:invoice/features/reports/reports_page.dart';
import 'package:invoice/features/settings/recurring_page.dart';
import 'package:invoice/features/documents/document_editor_page.dart';
import 'package:invoice/features/items/items_page.dart';
import 'package:invoice/features/onboarding/onboarding_page.dart';
import 'package:invoice/features/premium/paywall_page.dart';
import 'package:invoice/features/settings/settings_page.dart';
import 'package:invoice/features/settings/backup_page.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

/// Generates store-ready in-app screenshots (golden PNGs) for all locales.
/// Only runs when GENERATE_SCREENSHOTS=1 (screenshots workflow); skipped in CI.
///
/// Run locally:
///   GENERATE_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
void main() {
  if (Platform.environment['GENERATE_SCREENSHOTS'] != '1') {
    test('screenshots skipped (set GENERATE_SCREENSHOTS=1)', () {});
    return;
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    // Settings page shows the app version; no plugin in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (call) async => {
        'appName': 'invoice',
        'packageName': 'com.roidnet.invoice',
        'version': '1.0.1',
        'buildNumber': '2',
        'buildSignature': '',
      },
    );
    // Real fonts so goldens show actual typography (incl. Arabic).
    for (final f in [
      'Almarai-Regular.ttf',
      'Almarai-Bold.ttf',
      'Almarai-ExtraBold.ttf',
      'Almarai-Light.ttf',
    ]) {
      final data = File('assets/fonts/almarai/$f').readAsBytesSync();
      final loader = FontLoader('Almarai')
        ..addFont(Future.value(ByteData.view(data.buffer)));
      await loader.load();
    }
    for (final f in [
      'Inter-Regular.ttf',
      'Inter-Bold.ttf',
      'Inter-ExtraBold.ttf',
      'Inter-Light.ttf',
    ]) {
      final data = File('assets/fonts/inter/$f').readAsBytesSync();
      final loader = FontLoader('Inter')
        ..addFont(Future.value(ByteData.view(data.buffer)));
      await loader.load();
    }
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = File(
              '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
          .readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget page, {
    required String locale,
    Future<void> Function(WidgetTester tester)? after,
  }) async {
    final arabic = locale == 'ar';
    // Store targets: phone (Play feature frames), apple (App Store iPhone
    // Dynamic Island medium, 1179x2556), ipad (App Store iPad 13-inch).
    final sizeNameEnv = Platform.environment['GOLDEN_SIZE'] ?? 'phone';
    final (physical, ratio) = switch (sizeNameEnv) {
      'apple' => (const Size(1179, 2556), 3.0),
      'ipad' => (const Size(2064, 2752), 2.0),
      _ => (const Size(1170, 2532), 3.0),
    };
    final dir = sizeNameEnv == 'phone' ? 'goldens' : 'goldens/$sizeNameEnv';
    tester.view.physicalSize = physical;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialStateProvider.overrideWithValue(seedState(locale: locale)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(locale),
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
            Locale('tr'),
            Locale('es'),
            Locale('de'),
            Locale('fr'),
            Locale('pt'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(Brightness.light,
              Color(seedState(locale: locale).business.accentColor),
              arabic: arabic,
              fontFamily: brandFontFor(locale)).copyWith(
              // Headless captures paint elevation shadows as solid black
              // rings; flatten FAB elevation for the store shots only.
              floatingActionButtonTheme: const FloatingActionButtonThemeData(
                  elevation: 0,
                  focusElevation: 0,
                  hoverElevation: 0,
                  highlightElevation: 0)),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (after != null) {
      await after(tester);
      await tester.pumpAndSettle();
    }
    // test/goldens/ is gitignored: the captures are build output, not source,
    // so a fresh clone has no set to compare against. This used to fail the
    // run with "Could not be compared against non-existent file", which reads
    // as a broken app and is not one - say what is actually missing instead.
    final golden = File('$dir/${name}_$locale.png');
    if (!golden.existsSync()) {
      markTestSkipped(
          'no committed golden set at $dir - test/goldens is gitignored; '
          'run with --update-goldens to create it');
      return;
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden.path));
  }

  const locales = ['en', 'ar', 'tr', 'es', 'de', 'fr', 'pt'];
  group('screenshots', () {
    for (final locale in locales) {
      final tag = locale.toUpperCase();
      testWidgets(
          'home $tag', (t) => shot(t, 'home', const HomePage(), locale: locale));
      testWidgets('documents $tag',
          (t) => shot(t, 'documents', const DocumentsPage(), locale: locale));
      testWidgets(
          'detail $tag',
          (t) => shot(t, 'detail', const DocumentDetailPage(docId: 'd1'),
              locale: locale));
      testWidgets('clients $tag',
          (t) => shot(t, 'clients', const ClientsPage(), locale: locale));
      testWidgets('settings $tag',
          (t) => shot(t, 'settings', const SettingsPage(), locale: locale));
      // Reports opens on this month, and the seed is dated November, so the
      // default frame is the empty state. The all-time period is the screen
      // with the money on it, which is the one worth showing.
      const allTime = {
        'en': 'All',
        'ar': 'الكل',
        'tr': 'Tümü',
        'es': 'Todo',
        'de': 'Gesamt',
        'fr': 'Tout',
        'pt': 'Tudo',
      };
      testWidgets(
          'reports $tag',
          (t) => shot(t, 'reports', const ReportsPage(),
              locale: locale, after: (tester) async {
                await tester.tap(find.text(allTime[locale]!).first);
              }));
      testWidgets('recurring $tag',
          (t) => shot(t, 'recurring', const RecurringPage(), locale: locale));
      testWidgets(
          'editor $tag',
          (t) => shot(t, 'editor', const DocumentEditorPage(docId: 'd1'),
              locale: locale));
      testWidgets('items $tag',
          (t) => shot(t, 'items', const ItemsPage(), locale: locale));
      testWidgets('backup $tag',
          (t) => shot(t, 'backup', const BackupPage(), locale: locale));
      testWidgets('paywall $tag',
          (t) => shot(t, 'paywall', const PaywallPage(), locale: locale));
      testWidgets('onboarding $tag',
          (t) => shot(t, 'onboarding', const OnboardingPage(), locale: locale));
    }
  });
}
