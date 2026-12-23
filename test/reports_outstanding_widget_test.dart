import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/models/models.dart';
import 'package:invoice/core/store/app_store.dart';
import 'package:invoice/features/documents/document_detail_page.dart';
import 'package:invoice/features/home/home_page.dart';
import 'package:invoice/features/reports/reports_page.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

Widget wrap(Widget child, AppState state) {
  return ProviderScope(
    overrides: [initialStateProvider.overrideWithValue(state)],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    ),
  );
}

String amountForLabel(WidgetTester tester, String labelText) {
  final label = find.text(labelText);
  expect(label, findsOneWidget);
  final stat = find.ancestor(of: label, matching: find.byType(Column)).first;
  final amount = find.descendant(
    of: stat,
    matching: find.byWidgetPredicate(
      (widget) => widget is Text && (widget.data?.startsWith('SAR ') ?? false),
    ),
  );
  expect(amount, findsOneWidget);
  return tester.widget<Text>(amount).data!;
}

double parseSar(String formatted) =>
    double.parse(formatted.substring('SAR '.length).replaceAll(',', ''));

void main() {
  testWidgets('dashboard and reports show the same outstanding with a draft',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final base = seedState();
    final draft = InvoiceDocument(
      id: 'draft-proof',
      type: DocType.invoice,
      number: 'INV-0004',
      clientName: 'Draft client',
      issueDate: '2026-11-21',
      currency: 'SAR',
      items: [
        LineItem(description: 'Draft work', quantity: 1, unitPrice: 100),
      ],
      taxRate: 0,
      status: DocStatus.draft,
    );
    final state = base.copyWith(documents: [...base.documents, draft]);
    expect(
      state.documents.where((d) => d.status == DocStatus.draft),
      hasLength(1),
    );

    await tester.pumpWidget(wrap(const HomePage(), state));
    await tester.pumpAndSettle();
    final dashboardAmount = amountForLabel(tester, 'Outstanding');

    await tester.pumpWidget(wrap(const ReportsPage(), state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    final invoicedAmount = amountForLabel(tester, 'Invoiced');
    final collectedAmount = amountForLabel(tester, 'Collected');
    final reportsAmount = amountForLabel(tester, 'Outstanding');
    expect(find.text('Drafts not included: 1'), findsOneWidget);

    // The fixture's issued balances are SAR 5,762.50 + SAR 6,555.00.
    // The SAR 100 draft must not change either screen's outstanding figure.
    expect(dashboardAmount, 'SAR 12,317.50');
    expect(invoicedAmount, 'SAR 19,492.50');
    expect(collectedAmount, 'SAR 7,175');
    expect(reportsAmount, 'SAR 12,317.50');
    expect(reportsAmount, dashboardAmount);
    expect(
      parseSar(invoicedAmount) - parseSar(collectedAmount),
      parseSar(reportsAmount),
    );
    // Keep both screen values and the reconciliation figures in the test log.
    // ignore: avoid_print
    print(
      'Dashboard outstanding: $dashboardAmount | '
      'Reports outstanding: $reportsAmount | '
      'Reports invoiced: $invoicedAmount | '
      'Reports collected: $collectedAmount',
    );
  });

  testWidgets('a draft invoice offers no payment action', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final base = seedState();
    final draft = InvoiceDocument(
      id: 'draft-proof',
      type: DocType.invoice,
      number: 'INV-0004',
      clientName: 'Draft client',
      issueDate: '2026-11-21',
      currency: 'SAR',
      items: [LineItem(description: 'Draft work', quantity: 1, unitPrice: 100)],
      status: DocStatus.draft,
    );
    final state = base.copyWith(documents: [...base.documents, draft]);
    await tester.pumpWidget(
      wrap(const DocumentDetailPage(docId: 'draft-proof'), state),
    );
    await tester.pumpAndSettle();
    expect(find.text('Record payment'), findsNothing);
    expect(find.text('Mark as paid'), findsNothing);

    // Control: an issued invoice still offers both.
    await tester.pumpWidget(
      wrap(const DocumentDetailPage(docId: 'd4'), state),
    );
    await tester.pumpAndSettle();
    expect(find.text('Record payment'), findsOneWidget);
    expect(find.text('Mark as paid'), findsOneWidget);
  });
}
