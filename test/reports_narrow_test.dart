import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/store/app_store.dart';
import 'package:invoice/core/theme/app_theme.dart';
import 'package:invoice/features/reports/reports_page.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

/// At 390dp, the width every phone in the stores uses, two figures sat side by
/// side in a Row and the longest German and Turkish labels and amounts were cut
/// with an ellipsis (a silent clip, not an overflow exception, which is why a
/// plain widget test passed on the broken layout). These assert the two things
/// that were actually wrong: no text on the reports card is cut short, and two
/// figures never sit against each other.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const labels = {
    'de': 'In Rechnung gestellt',
    'tr': 'Faturalanan',
    'en': 'Invoiced',
  };

  for (final locale in labels.keys) {
    testWidgets('reports reads whole at 390dp in $locale', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532); // 390dp at 3x
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialStateProvider.overrideWithValue(seedState(arabic: false)),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            supportedLocales: const [Locale('en'), Locale('de'), Locale('tr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: appTheme(
              Brightness.light,
              const Color(0xFF2F6FED),
              arabic: false,
              fontFamily: brandFontFor(locale),
            ),
            home: const ReportsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The seed is dated November, so the all-time period is where money shows.
      final allTime = find.text(switch (locale) {
        'de' => 'Gesamt',
        'tr' => 'Tümü',
        _ => 'All',
      });
      if (allTime.evaluate().isNotEmpty) {
        await tester.tap(allTime.first);
        await tester.pumpAndSettle();
      }

      expect(find.text(labels[locale]!), findsWidgets);

      // 1. Nothing on the card is cut with an ellipsis.
      final cut = <String>[];
      for (final element in find.byType(RichText).evaluate()) {
        final p = element.renderObject as RenderParagraph;
        if (p.didExceedMaxLines) cut.add(p.text.toPlainText());
      }
      expect(cut, isEmpty, reason: 'text clipped at 390dp in $locale: $cut');

      // 2. Two figures on one line keep a real gap between them.
      final money = <Rect>[];
      for (final element in find.byType(RichText).evaluate()) {
        final p = element.renderObject as RenderParagraph;
        if (p.text.toPlainText().contains('SAR')) {
          money.add(MatrixUtils.transformRect(
            p.getTransformTo(null),
            Offset.zero & p.size,
          ));
        }
      }
      expect(money.length, greaterThanOrEqualTo(4));
      for (var i = 0; i < money.length; i++) {
        for (var j = i + 1; j < money.length; j++) {
          final a = money[i], b = money[j];
          final overlapY = a.top < b.bottom && b.top < a.bottom;
          if (!overlapY) continue;
          final gap = a.left > b.left ? a.left - b.right : b.left - a.right;
          expect(gap, greaterThanOrEqualTo(8),
              reason: 'two figures touch at 390dp in $locale: '
                  '"${a.left},${a.right}" vs "${b.left},${b.right}"');
        }
      }
    });
  }
}
