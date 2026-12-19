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

  // The all-time period label and the card's first label, in each language.
  const allTimeLabel = {
    'de': 'Gesamt',
    'tr': 'Tümü',
    'fr': 'Tout',
    'es': 'Todo',
    'pt': 'Tudo',
    'en': 'All',
    'ar': 'الكل',
  };

  // The first label of the card in each language the app ships.
  const labels = {
    'de': 'In Rechnung gestellt',
    'tr': 'Faturalanan',
    'fr': 'Facturé',
    'es': 'Facturado',
    'pt': 'Faturado',
    'en': 'Invoiced',
    'ar': 'المُفوتر',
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
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
              Locale('de'),
              Locale('tr'),
              Locale('fr'),
              Locale('es'),
              Locale('pt'),
            ],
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
      // The seed is dated November, so the all-time period is where money shows.
      final allTime = find.text(allTimeLabel[locale]!);
      expect(allTime, findsWidgets, reason: 'no $locale all-time segment');
      await tester.tap(allTime.first);
      await tester.pumpAndSettle();

      expect(find.text(labels[locale]!), findsWidgets);

      // 1. Nothing on the card is cut with an ellipsis.
      final cut = <String>[];
      for (final element in find.byType(RichText).evaluate()) {
        final p = element.renderObject as RenderParagraph;
        if (p.didExceedMaxLines) cut.add(p.text.toPlainText());
      }
      expect(cut, isEmpty, reason: 'text clipped at 390dp in $locale: $cut');

      // The bare currency heading is gone: every figure already carries it.
      final bare = <String>[];
      for (final element in find.byType(RichText).evaluate()) {
        final t = (element.renderObject as RenderParagraph).text.toPlainText();
        if (t.trim() == 'SAR') bare.add(t);
      }
      expect(bare, isEmpty, reason: 'a bare currency heading is back in $locale');

      // 2. Two figures on one line keep a real gap between them.
      final money = <Rect>[];
      for (final element in find.byType(RichText).evaluate()) {
        final p = element.renderObject as RenderParagraph;
        final t = p.text.toPlainText();
        // A figure: a currency token and a digit. Arabic writes both its own
        // currency abbreviation and its own digits.
        final isMoney = (t.contains('SAR') ||
                t.contains('ر.س') ||
                t.contains('﷼')) &&
            RegExp(r'[0-9\u0660-\u0669]').hasMatch(t);
        if (isMoney) {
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
