import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/store/app_store.dart';
import 'package:invoice/features/documents/documents_page.dart';
import 'package:invoice/features/home/home_page.dart';
import 'package:invoice/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

Widget wrap(Widget child, {bool arabic = false}) {
  return ProviderScope(
    overrides: [
      initialStateProvider.overrideWithValue(seedState(arabic: arabic)),
    ],
    child: MaterialApp(
      locale: Locale(arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    ),
  );
}

void main() {
  testWidgets('home renders dashboard with seeded data (EN)', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.textContaining('Roid Tech Trading'), findsWidgets);
    expect(find.textContaining('Recent documents'), findsWidgets);
  });

  testWidgets('home renders Arabic dashboard (AR)', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const HomePage(), arabic: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('شركة رويد للتجارة'), findsWidgets);
  });

  testWidgets('documents page lists invoice, estimate and receipt',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const DocumentsPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('INV-0003'), findsWidgets);
    expect(find.textContaining('EST-0002'), findsWidgets);
    expect(find.textContaining('RCT-0001'), findsWidgets);
  });

  testWidgets('settings page renders sections', (tester) async {
    await tester.pumpWidget(wrap(const SettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });
}
