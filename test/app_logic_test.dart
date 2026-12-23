import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/models/models.dart';
import 'package:invoice/core/money.dart';
import 'package:invoice/core/store/app_store.dart';

void main() {
  group('document math', () {
    test('subtotal, discount, tax, shipping, total', () {
      const doc = InvoiceDocument(
        id: 'x',
        type: DocType.invoice,
        items: [
          LineItem(description: 'a', quantity: 2, unitPrice: 100),
          LineItem(description: 'b', quantity: 1, unitPrice: 50),
        ],
        discountType: DiscountType.percent,
        discountValue: 10,
        taxRate: 15,
        shipping: 5,
      );
      expect(doc.subtotal, 250);
      expect(doc.discountAmount, 25);
      expect(doc.taxable, 225);
      expect(doc.taxAmount, closeTo(33.75, 0.0001));
      expect(doc.total, closeTo(263.75, 0.0001));
    });

    test('per-line tax rates aggregate, fallback to document rate', () {
      const doc = InvoiceDocument(
        id: 'x',
        type: DocType.invoice,
        items: [
          LineItem(description: 'a', quantity: 1, unitPrice: 100, taxRate: 20),
          LineItem(description: 'b', quantity: 1, unitPrice: 50, taxRate: 8),
          LineItem(description: 'c', quantity: 2, unitPrice: 25),
        ],
        taxRate: 15,
      );
      expect(doc.hasPerLineTax, isTrue);
      // 100*20% + 50*8% + 50*15% = 20 + 4 + 7.5
      expect(doc.taxAmount, closeTo(31.5, 0.0001));
      expect(doc.total, closeTo(231.5, 0.0001));
    });

    test('per-line tax scales with document discount', () {
      const doc = InvoiceDocument(
        id: 'x',
        type: DocType.invoice,
        items: [
          LineItem(description: 'a', quantity: 1, unitPrice: 100, taxRate: 20),
          LineItem(description: 'b', quantity: 1, unitPrice: 100, taxRate: 10),
        ],
        discountType: DiscountType.percent,
        discountValue: 50,
      );
      // Raw tax 30, discount halves the base -> 15
      expect(doc.taxAmount, closeTo(15, 0.0001));
      expect(doc.total, closeTo(115, 0.0001));
    });

    test('per-line tax round-trips through JSON', () {
      const item = LineItem(
          description: 'a', quantity: 1, unitPrice: 10, taxRate: 7.5);
      final restored = LineItem.fromJson(item.toJson());
      expect(restored.taxRate, 7.5);
      const plain = LineItem(description: 'b');
      expect(plain.toJson().containsKey('taxRate'), isFalse);
      expect(LineItem.fromJson(plain.toJson()).taxRate, isNull);
    });

    test('fixed discount clamps at subtotal', () {
      const doc = InvoiceDocument(
        id: 'x',
        type: DocType.invoice,
        items: [LineItem(description: 'a', quantity: 1, unitPrice: 40)],
        discountType: DiscountType.amount,
        discountValue: 100,
      );
      expect(doc.discountAmount, 40);
      expect(doc.total, 0);
    });

    test('overdue only for unpaid invoices past due date', () {
      final overdue = InvoiceDocument(
        id: 'x',
        type: DocType.invoice,
        dueDate: '2020-01-01',
        status: DocStatus.sent,
      );
      expect(overdue.isOverdue, isTrue);
      expect(overdue.copyWith(status: DocStatus.paid).isOverdue, isFalse);
      const noDate = InvoiceDocument(id: 'y', type: DocType.invoice);
      expect(noDate.isOverdue, isFalse);
    });
  });

  group('money formatting', () {
    test('formatMoney en and ar', () {
      expect(formatMoney(1234.5, 'USD', 'en'), '\$1,234.50');
      final ar = formatMoney(100, 'SAR', 'ar');
      expect(ar.contains('ر.س'), isTrue);
    });

    test('currency lookup falls back safely', () {
      expect(currencyInfo('XXX').code, 'XXX');
      expect(currencyInfo('SAR').decimals, 2);
    });
  });

  group('store', () {
    ProviderContainer makeContainer([AppState? initial]) {
      final c = ProviderContainer(overrides: [
        initialStateProvider.overrideWithValue(initial ?? const AppState()),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('allocateNumber uses prefixes and increments per type', () {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      expect(ctrl.allocateNumber(DocType.invoice), 'INV-0001');
      expect(ctrl.allocateNumber(DocType.invoice), 'INV-0002');
      expect(ctrl.allocateNumber(DocType.estimate), 'EST-0001');
      expect(ctrl.allocateNumber(DocType.receipt), 'RCT-0001');
    });

    test('saveDocument inserts then updates by id', () {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      final saved = ctrl.saveDocument(const InvoiceDocument(
          id: '', type: DocType.invoice, number: 'INV-0001'));
      expect(saved.id, isNotEmpty);
      expect(container.read(appProvider).documents.length, 1);
      ctrl.saveDocument(saved.copyWith(notes: 'hi'));
      final docs = container.read(appProvider).documents;
      expect(docs.length, 1);
      expect(docs.first.notes, 'hi');
    });

    test('recordPayment flips to partiallyPaid then paid', () {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      final doc = ctrl.saveDocument(const InvoiceDocument(
        id: '',
        type: DocType.invoice,
        number: 'INV-0001',
        status: DocStatus.sent,
        items: [LineItem(description: 'a', quantity: 1, unitPrice: 100)],
      ));
      ctrl.recordPayment(doc.id, 40);
      var d = container.read(appProvider).documents.first;
      expect(d.status, DocStatus.partiallyPaid);
      expect(d.amountPaid, 40);
      ctrl.recordPayment(doc.id, 60);
      d = container.read(appProvider).documents.first;
      expect(d.status, DocStatus.paid);
      expect(d.balanceDue, closeTo(0, 0.0001));
    });

    test('recordPayment refuses a draft invoice', () {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      final doc = ctrl.saveDocument(const InvoiceDocument(
        id: '',
        type: DocType.invoice,
        number: 'INV-0001',
        status: DocStatus.draft,
        items: [LineItem(description: 'a', quantity: 1, unitPrice: 100)],
      ));
      ctrl.recordPayment(doc.id, 40);
      final d = container.read(appProvider).documents.first;
      expect(d.status, DocStatus.draft);
      expect(d.amountPaid, 0);
    });

    test('estimate converts to invoice with new number and link', () {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      final est = ctrl.saveDocument(const InvoiceDocument(
        id: '',
        type: DocType.estimate,
        number: 'EST-0001',
        clientName: 'Khaled',
        items: [LineItem(description: 'a', quantity: 1, unitPrice: 100)],
      ));
      final inv = ctrl.convertEstimateToInvoice(est.id);
      expect(inv.type, DocType.invoice);
      expect(inv.number, 'INV-0001');
      expect(inv.clientName, 'Khaled');
      expect(inv.items.single.unitPrice, 100);
      final updatedEst = container
          .read(appProvider)
          .documents
          .firstWhere((d) => d.id == est.id);
      expect(updatedEst.linkedDocId, inv.id);
    });

    test('backup export/import round-trips state', () async {
      final container = makeContainer();
      final ctrl = container.read(appProvider.notifier);
      ctrl.saveClient(const Client(id: '', name: 'Ahmed'));
      ctrl.saveDocument(const InvoiceDocument(
          id: '', type: DocType.invoice, number: 'INV-0001'));
      final json = ctrl.exportJson();

      final container2 = makeContainer();
      final ctrl2 = container2.read(appProvider.notifier);
      expect(await ctrl2.importJson(json), isTrue);
      final s = container2.read(appProvider);
      expect(s.clients.single.name, 'Ahmed');
      expect(s.documents.single.number, 'INV-0001');
      expect(await ctrl2.importJson('not json'), isFalse);
    });
  });
}
