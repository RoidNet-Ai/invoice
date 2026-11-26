import 'package:invoice/core/models/models.dart';
import 'package:invoice/core/store/app_store.dart';

/// Realistic demo data used by widget tests and the screenshot generator.
AppState seedState({bool arabic = false}) {
  final business = arabic
      ? const BusinessProfile(
          name: 'شركة رويد للتجارة',
          owner: 'محمد رمضان',
          email: 'billing@roidtech.sa',
          phone: '+966 55 123 4567',
          address: 'الرياض، حي العليا، طريق الملك فهد',
          taxId: '310123456700003',
          website: 'www.roidtech.sa',
          defaultCurrency: 'SAR',
          defaultTaxRate: 15,
          defaultNotes: 'شكراً لتعاملكم معنا.',
          defaultTerms: 'الدفع خلال 14 يوماً من تاريخ الفاتورة.',
          defaultDueDays: 14,
          nextInvoiceNumber: 4,
          nextEstimateNumber: 3,
          nextReceiptNumber: 2,
        )
      : const BusinessProfile(
          name: 'Roid Tech Trading',
          owner: 'Muhammad Ramadan',
          email: 'billing@roidtech.sa',
          phone: '+966 55 123 4567',
          address: 'Riyadh, Olaya, King Fahd Rd',
          taxId: '310123456700003',
          website: 'www.roidtech.sa',
          defaultCurrency: 'SAR',
          defaultTaxRate: 15,
          defaultNotes: 'Thank you for your business.',
          defaultTerms: 'Payment due within 14 days of invoice date.',
          defaultDueDays: 14,
          nextInvoiceNumber: 4,
          nextEstimateNumber: 3,
          nextReceiptNumber: 2,
        );

  final client = arabic
      ? const Client(
          id: 'c1',
          name: 'خالد العتيبي',
          company: 'مؤسسة الأفق للمقاولات',
          email: 'khaled@ofoq.sa',
          phone: '+966 50 987 6543',
          address: 'جدة، حي الروضة',
          createdAt: '2026-11-01',
        )
      : const Client(
          id: 'c1',
          name: 'Khaled Al-Otaibi',
          company: 'Ofoq Contracting Co.',
          email: 'khaled@ofoq.sa',
          phone: '+966 50 987 6543',
          address: 'Jeddah, Al Rawda',
          createdAt: '2026-11-01',
        );

  final items = arabic
      ? const [
          CatalogItem(
              id: 'i1',
              name: 'تصميم موقع إلكتروني',
              unitPrice: 4500,
              unit: 'مشروع'),
          CatalogItem(
              id: 'i2',
              name: 'استضافة سنوية',
              unitPrice: 1200,
              unit: 'سنة'),
          CatalogItem(
              id: 'i3',
              name: 'دعم فني شهري',
              unitPrice: 350,
              unit: 'شهر'),
        ]
      : const [
          CatalogItem(
              id: 'i1',
              name: 'Website design',
              unitPrice: 4500,
              unit: 'project'),
          CatalogItem(
              id: 'i2',
              name: 'Annual hosting',
              unitPrice: 1200,
              unit: 'year'),
          CatalogItem(
              id: 'i3',
              name: 'Monthly support',
              unitPrice: 350,
              unit: 'month'),
        ];

  final lineItems = arabic
      ? const [
          LineItem(
              description: 'تصميم موقع إلكتروني - باقة كاملة',
              quantity: 1,
              unitPrice: 4500,
              unit: 'مشروع'),
          LineItem(
              description: 'استضافة سنوية مع شهادة أمان',
              quantity: 1,
              unitPrice: 1200,
              unit: 'سنة'),
          LineItem(
              description: 'دعم فني شهري',
              quantity: 3,
              unitPrice: 350,
              unit: 'شهر'),
        ]
      : const [
          LineItem(
              description: 'Website design - full package',
              quantity: 1,
              unitPrice: 4500,
              unit: 'project'),
          LineItem(
              description: 'Annual hosting with SSL',
              quantity: 1,
              unitPrice: 1200,
              unit: 'year'),
          LineItem(
              description: 'Monthly technical support',
              quantity: 3,
              unitPrice: 350,
              unit: 'month'),
        ];

  final invoice = InvoiceDocument(
    id: 'd1',
    type: DocType.invoice,
    number: 'INV-0003',
    clientId: 'c1',
    clientName: client.name,
    clientCompany: client.company,
    clientEmail: client.email,
    clientPhone: client.phone,
    clientAddress: client.address,
    issueDate: '2026-11-20',
    dueDate: '2026-12-04',
    currency: 'SAR',
    items: lineItems,
    taxRate: 15,
    amountPaid: 2000,
    notes: arabic ? 'شكراً لتعاملكم معنا.' : 'Thank you for your business.',
    terms: arabic
        ? 'الدفع خلال 14 يوماً من تاريخ الفاتورة.'
        : 'Payment due within 14 days of invoice date.',
    status: DocStatus.partiallyPaid,
    createdAt: '2026-11-20',
    updatedAt: '2026-11-20',
  );

  final estimate = InvoiceDocument(
    id: 'd2',
    type: DocType.estimate,
    number: 'EST-0002',
    clientId: 'c1',
    clientName: client.name,
    clientCompany: client.company,
    issueDate: '2026-11-18',
    dueDate: '2026-12-18',
    currency: 'SAR',
    items: lineItems.take(1).toList(),
    taxRate: 15,
    status: DocStatus.sent,
    createdAt: '2026-11-18',
    updatedAt: '2026-11-18',
  );

  final receipt = InvoiceDocument(
    id: 'd3',
    type: DocType.receipt,
    number: 'RCT-0001',
    clientId: 'c1',
    clientName: client.name,
    clientCompany: client.company,
    issueDate: '2026-11-15',
    currency: 'SAR',
    items: lineItems.take(2).toList(),
    taxRate: 15,
    amountPaid: 0,
    linkedDocId: 'd1',
    status: DocStatus.paid,
    createdAt: '2026-11-15',
    updatedAt: '2026-11-15',
  );

  return AppState(
    business: business,
    clients: [client],
    catalog: items,
    documents: [invoice, estimate, receipt],
    localeCode: arabic ? 'ar' : 'en',
    onboardingDone: true,
  );
}
