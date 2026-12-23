import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/models/models.dart';
import 'package:invoice/features/reports/report_data.dart';

InvoiceDocument inv({
  String id = 'x',
  DocType type = DocType.invoice,
  DocStatus status = DocStatus.sent,
  String issue = '2026-11-10',
  String due = '2026-11-24',
  String currency = 'SAR',
  double price = 100,
  double paid = 0,
  String client = 'A',
}) =>
    InvoiceDocument(
      id: id,
      type: type,
      clientName: client,
      issueDate: issue,
      dueDate: due,
      currency: currency,
      status: status,
      amountPaid: paid,
      items: [LineItem(description: 'w', quantity: 1, unitPrice: price)],
    );

void main() {
  test('periodRange thisMonth bounds', () {
    final (from, to) =
        periodRange(ReportPeriod.thisMonth, DateTime(2026, 11, 15));
    expect(from, '2026-11-01');
    expect(to, '2026-11-30');
  });

  test('docsInRange filters by issue date', () {
    final docs = [inv(issue: '2026-10-31'), inv(issue: '2026-11-01')];
    final out = docsInRange(docs, ('2026-11-01', '2026-11-30'));
    expect(out.length, 1);
    expect(out.single.issueDate, '2026-11-01');
  });

  test('aggregateByCurrency sums invoices only, clamps overpayment', () {
    final docs = [
      inv(currency: 'SAR', price: 100, paid: 40),
      inv(id: 'y', type: DocType.receipt, price: 50),
      inv(
        id: 'z',
        currency: 'USD',
        price: 200,
        paid: 250,
        status: DocStatus.paid,
      ),
    ];
    final t = aggregateByCurrency(docs);
    expect(t['SAR']!.invoiced, 100);
    expect(t['SAR']!.collected, 40);
    expect(t['USD']!.collected, 200);
    expect(t['USD']!.outstanding, 0);
    expect(t['SAR']!.invoiceCount, 1);
  });

  test('perClient groups and sorts by invoiced', () {
    final docs = [
      inv(client: 'Small', price: 10),
      inv(id: 'y', client: 'Big', price: 500),
      inv(id: 'z', client: 'Big', price: 100, type: DocType.estimate),
    ];
    final list = perClient(docs, 'SAR');
    expect(list.length, 2);
    expect(list.first.name, 'Big');
    expect(list.first.invoiced, 500);
  });

  test('buildCsv escapes quotes and writes one row per doc', () {
    final csv = buildCsv([inv(client: 'ACME, "Inc"')]);
    final lines = csv.trim().split('\n');
    expect(lines.length, 2);
    expect(lines[0], startsWith('number,type,status'));
    expect(lines[1], contains('"ACME, ""Inc"""'));
    expect(lines[1], contains('100.00'));
  });

  test('RecurringRule.step advances by frequency', () {
    expect(RecurringRule.step('2026-01-31', RecurringFrequency.monthly),
        '2026-02-28');
    expect(RecurringRule.step('2026-11-27', RecurringFrequency.weekly),
        '2026-12-04');
    expect(RecurringRule.step('2026-11-27', RecurringFrequency.yearly),
        '2027-11-27');
  });
}
