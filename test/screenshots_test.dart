import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:invoice/features/settings/settings_page.dart';
import 'package:invoice/features/settings/backup_page.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

/// Generates store-ready in-app screenshots (golden PNGs) for both locales.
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
    required bool arabic,
  }) async {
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
          initialStateProvider.overrideWithValue(seedState(arabic: arabic)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(Brightness.light,
              Color(seedState(arabic: arabic).business.accentColor),
              arabic: arabic),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('$dir/${name}_${arabic ? 'ar' : 'en'}.png'));
  }

  group('screenshots', () {
    for (final arabic in [false, true]) {
      testWidgets('home ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'home', const HomePage(), arabic: arabic));
      testWidgets('documents ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'documents', const DocumentsPage(), arabic: arabic));
      testWidgets(
          'detail ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'detail', const DocumentDetailPage(docId: 'd1'),
              arabic: arabic));
      testWidgets('clients ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'clients', const ClientsPage(), arabic: arabic));
      testWidgets('settings ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'settings', const SettingsPage(), arabic: arabic));
      testWidgets('reports ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'reports', const ReportsPage(), arabic: arabic));
      testWidgets('recurring ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'recurring', const RecurringPage(), arabic: arabic));
      testWidgets('editor ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'editor', const DocumentEditorPage(docId: 'd1'),
              arabic: arabic));
      testWidgets('items ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'items', const ItemsPage(), arabic: arabic));
      testWidgets('backup ${arabic ? "AR" : "EN"}',
          (t) => shot(t, 'backup', const BackupPage(), arabic: arabic));
    }
  });
}
