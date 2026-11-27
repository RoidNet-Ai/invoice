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

  final extraClients = arabic
      ? const [
          Client(
              id: 'c2',
              name: 'سارة المنصوري',
              company: 'استوديو النخبة للتصميم',
              email: 'sara@nokhba.sa',
              phone: '+966 54 222 3344',
              address: 'الرياض، حي الياسمين',
              createdAt: '2026-10-12'),
          Client(
              id: 'c3',
              name: 'عبدالله الشمري',
              company: 'شركة البناء الحديث',
              email: 'abdullah@modernbuild.sa',
              phone: '+966 56 777 8899',
              address: 'الدمام، حي الشاطئ',
              createdAt: '2026-09-03'),
          Client(
              id: 'c4',
              name: 'نورة القحطاني',
              company: 'متجر أناقة',
              email: 'noura@anaqa.store',
              phone: '+966 55 444 1122',
              address: 'جدة، حي السلامة',
              createdAt: '2026-11-10'),
          Client(
              id: 'c5',
              name: 'فهد العتيبي',
              company: 'مؤسسة الأفق للتجارة',
              email: 'fahad@ofoq.trade',
              phone: '+966 53 888 2211',
              address: 'الرياض، طريق الملك فهد',
              createdAt: '2026-08-21'),
          Client(
              id: 'c6',
              name: 'ريم الدوسري',
              company: 'مقهى ريف',
              email: 'reem@reef.cafe',
              phone: '+966 50 333 9988',
              address: 'الخبر، حي العقربية',
              createdAt: '2026-07-15'),
          Client(
              id: 'c7',
              name: 'ماجد الحربي',
              company: 'ورشة الإتقان',
              email: 'majed@itqan.work',
              phone: '+966 59 111 6655',
              address: 'جدة، حي الروضة',
              createdAt: '2026-06-02'),

        ]
      : const [
          Client(
              id: 'c2',
              name: 'Sara Al-Mansouri',
              company: 'Nokhba Design Studio',
              email: 'sara@nokhba.sa',
              phone: '+966 54 222 3344',
              address: 'Riyadh, Al Yasmin',
              createdAt: '2026-10-12'),
          Client(
              id: 'c3',
              name: 'Abdullah Al-Shammari',
              company: 'Modern Build Co.',
              email: 'abdullah@modernbuild.sa',
              phone: '+966 56 777 8899',
              address: 'Dammam, Al Shati',
              createdAt: '2026-09-03'),
          Client(
              id: 'c4',
              name: 'Noura Al-Qahtani',
              company: 'Anaqa Store',
              email: 'noura@anaqa.store',
              phone: '+966 55 444 1122',
              address: 'Jeddah, Al Salama',
              createdAt: '2026-11-10'),
          Client(
              id: 'c5',
              name: 'Fahad Al-Otaibi',
              company: 'Ofoq Trading Est.',
              email: 'fahad@ofoq.trade',
              phone: '+966 53 888 2211',
              address: 'Riyadh, King Fahd Rd',
              createdAt: '2026-08-21'),
          Client(
              id: 'c6',
              name: 'Reem Al-Dossari',
              company: 'Reef Cafe',
              email: 'reem@reef.cafe',
              phone: '+966 50 333 9988',
              address: 'Khobar, Al Aqrabiyah',
              createdAt: '2026-07-15'),
          Client(
              id: 'c7',
              name: 'Majed Al-Harbi',
              company: 'Itqan Workshop',
              email: 'majed@itqan.work',
              phone: '+966 59 111 6655',
              address: 'Jeddah, Al Rawdah',
              createdAt: '2026-06-02'),

        ];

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

  final invoice2 = InvoiceDocument(
    id: 'd4',
    type: DocType.invoice,
    number: 'INV-0002',
    clientId: 'c2',
    clientName: extraClients[0].name,
    clientCompany: extraClients[0].company,
    issueDate: '2026-11-08',
    dueDate: '2026-11-22',
    currency: 'SAR',
    items: lineItems.take(2).toList(),
    taxRate: 15,
    amountPaid: 0,
    status: DocStatus.sent,
    createdAt: '2026-11-08',
    updatedAt: '2026-11-08',
  );

  final estimate2 = InvoiceDocument(
    id: 'd5',
    type: DocType.estimate,
    number: 'EST-0001',
    clientId: 'c3',
    clientName: extraClients[1].name,
    clientCompany: extraClients[1].company,
    issueDate: '2026-11-05',
    dueDate: '2026-12-05',
    currency: 'SAR',
    items: lineItems.take(3).toList(),
    taxRate: 15,
    status: DocStatus.accepted,
    linkedDocId: 'd1',
    createdAt: '2026-11-05',
    updatedAt: '2026-11-12',
  );

  final invoice3 = InvoiceDocument(
    id: 'd6',
    type: DocType.invoice,
    number: 'INV-0001',
    clientId: 'c4',
    clientName: extraClients[2].name,
    clientCompany: extraClients[2].company,
    issueDate: '2026-10-28',
    dueDate: '2026-11-11',
    currency: 'SAR',
    items: lineItems.take(1).toList(),
    taxRate: 15,
    amountPaid: 5175,
    status: DocStatus.paid,
    createdAt: '2026-10-28',
    updatedAt: '2026-11-09',
  );

  return AppState(
    business: business,
    clients: [client, ...extraClients],
    catalog: items,
    documents: [invoice, estimate, receipt, invoice2, estimate2, invoice3],
    recurringRules: [
      RecurringRule(
        id: 'r1',
        template: invoice,
        frequency: RecurringFrequency.monthly,
        nextRun: '2026-12-20',
      ),
    ],
    localeCode: arabic ? 'ar' : 'en',
    onboardingDone: true,
  );
}
