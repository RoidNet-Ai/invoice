import '../../core/models/models.dart';

/// Reporting periods offered on the reports screen.
enum ReportPeriod { thisMonth, lastMonth, thisYear, allTime }

/// Inclusive date range for a period, in local time, as yyyy-MM-dd keys.
(String, String) periodRange(ReportPeriod p, DateTime now) {
  String k(DateTime d) => dateKey(d);
  return switch (p) {
    ReportPeriod.thisMonth => (
      k(DateTime(now.year, now.month)),
      k(DateTime(now.year, now.month + 1, 0)),
    ),
    ReportPeriod.lastMonth => (
      k(DateTime(now.year, now.month - 1)),
      k(DateTime(now.year, now.month, 0)),
    ),
    ReportPeriod.thisYear => (
      k(DateTime(now.year)),
      k(DateTime(now.year, 12, 31)),
    ),
    ReportPeriod.allTime => ('0000-01-01', '9999-12-31'),
  };
}

/// Documents issued inside [range] (inclusive string compare on date keys).
List<InvoiceDocument> docsInRange(
  List<InvoiceDocument> docs,
  (String, String) range,
) => docs
    .where(
      (d) =>
          d.issueDate.isNotEmpty &&
          d.issueDate.compareTo(range.$1) >= 0 &&
          d.issueDate.compareTo(range.$2) <= 0,
    )
    .toList();

/// Money totals for one currency bucket.
class CurrencyTotals {
  CurrencyTotals(this.currency);

  final String currency;
  double invoiced = 0; // sum of issued invoice totals, excluding drafts/cancelled
  double collected = 0; // sum of amountPaid on invoices
  double outstanding = 0; // balances due on issued, unpaid invoices
  int draftCount = 0;
  int invoiceCount = 0;
  int overdueCount = 0;
  double overdueAmount = 0;
}

/// Aggregates invoices by currency. Estimates/receipts excluded from totals
/// (receipts settle invoices, so counting them would double-count).
Map<String, CurrencyTotals> aggregateByCurrency(List<InvoiceDocument> docs) {
  final out = <String, CurrencyTotals>{};
  for (final d in docs.where((d) => d.type == DocType.invoice)) {
    final t = out.putIfAbsent(d.currency, () => CurrencyTotals(d.currency));
    if (d.status == DocStatus.draft) t.draftCount++;
    if (d.status != DocStatus.draft && d.status != DocStatus.cancelled) {
      t.invoiced += d.total;
    }
    t.collected += d.amountPaid.clamp(0, d.total);
    if (d.status != DocStatus.draft &&
        d.status != DocStatus.cancelled &&
        d.status != DocStatus.paid) {
      t.outstanding += d.balanceDue;
    }
    t.invoiceCount++;
    if (d.isOverdue) {
      t.overdueCount++;
      t.overdueAmount += d.balanceDue;
    }
  }
  return out;
}

/// Per-client invoiced/collected totals inside one currency bucket.
class ClientTotals {
  ClientTotals(this.name);

  final String name;
  double invoiced = 0;
  double collected = 0;
  int count = 0;
}

List<ClientTotals> perClient(List<InvoiceDocument> docs, String currency) {
  final map = <String, ClientTotals>{};
  for (final d in docs.where(
    (d) => d.type == DocType.invoice && d.currency == currency,
  )) {
    final name = d.clientName.isNotEmpty
        ? d.clientName
        : (d.clientCompany.isNotEmpty ? d.clientCompany : '-');
    final t = map.putIfAbsent(name, () => ClientTotals(name));
    t.invoiced += d.total;
    t.collected += d.amountPaid.clamp(0, d.total);
    t.count++;
  }
  final list = map.values.toList()
    ..sort((a, b) => b.invoiced.compareTo(a.invoiced));
  return list;
}

String _csvCell(String v) => '"${v.replaceAll('"', '""')}"';

/// One CSV row per document (all types) in the range, plus a header.
/// Values are raw numbers (dot decimal) so spreadsheets parse them.
String buildCsv(List<InvoiceDocument> docs) {
  final b = StringBuffer()
    ..writeln(
      'number,type,status,client,company,issue_date,due_date,currency,subtotal,discount,tax,shipping,total,paid,balance',
    );
  for (final d in docs) {
    final client = d.clientName;
    b.writeln(
      [
        _csvCell(d.number),
        d.type.name,
        d.status.name,
        _csvCell(client),
        _csvCell(d.clientCompany),
        d.issueDate,
        d.dueDate,
        d.currency,
        d.subtotal.toStringAsFixed(2),
        d.discountAmount.toStringAsFixed(2),
        d.taxAmount.toStringAsFixed(2),
        d.shipping.toStringAsFixed(2),
        d.total.toStringAsFixed(2),
        d.amountPaid.toStringAsFixed(2),
        d.balanceDue.toStringAsFixed(2),
      ].join(','),
    );
  }
  return b.toString();
}
