import 'package:invoice/core/models/models.dart';
import 'package:invoice/core/store/app_store.dart';

/// Realistic demo data used by widget tests and the screenshot generator.
///
/// The sample content follows [locale], not only the UI: a Turkish store frame
/// must not carry an English line-item description or unit. [arabic] stays for
/// the older tests that only switch the UI language.
AppState seedState({bool arabic = false, String locale = 'en'}) {
  final lang = arabic ? 'ar' : locale;
  final t = _seedText(lang);

  final business = BusinessProfile(
    name: t.businessName,
    owner: t.owner,
    email: 'billing@roidtech.sa',
    phone: '+966 55 123 4567',
    address: t.address,
    taxId: '310123456700003',
    website: 'www.roidtech.sa',
    defaultCurrency: 'SAR',
    defaultTaxRate: 15,
    defaultNotes: t.notes,
    defaultTerms: t.terms,
    defaultDueDays: 14,
    nextInvoiceNumber: 4,
    nextEstimateNumber: 3,
    nextReceiptNumber: 2,
  );

  final client = Client(
    id: 'c1',
    name: t.clientName,
    company: t.clientCompany,
    email: 'khaled@ofoq.sa',
    phone: '+966 50 987 6543',
    address: t.clientAddress,
    createdAt: '2026-11-01',
  );

  // Client names and company names are the business's own records, not app
  // copy, so the list itself stays put; only the sample prose above is
  // translated.
  final extraClients = arabic ? _extraClientsAr : _extraClientsLatin;

  final items = [
    for (final c in t.catalog)
      CatalogItem(id: c.id, name: c.name, unitPrice: c.price, unit: c.unit),
  ];

  final lineItems = [
    for (final l in t.lineItems)
      LineItem(
        description: l.description,
        quantity: l.quantity,
        unitPrice: l.price,
        unit: l.unit,
      ),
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
    notes: t.notes,
    terms: t.terms,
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
    localeCode: lang,
    onboardingDone: true,
  );
}

const List<Client> _extraClientsAr = [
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
      company: 'مقهى الريف',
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
];

const List<Client> _extraClientsLatin = [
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

class _SeedItem {
  const _SeedItem(this.id, this.name, this.price, this.unit);
  final String id;
  final String name;
  final double price;
  final String unit;
}

class _SeedLine {
  const _SeedLine(this.description, this.quantity, this.price, this.unit);
  final String description;
  final double quantity;
  final double price;
  final String unit;
}

/// The sample prose for one language: the app's own demo content, translated
/// rather than reused in English inside a non-English store frame.
class _SeedText {
  const _SeedText({
    required this.businessName,
    required this.owner,
    required this.address,
    required this.notes,
    required this.terms,
    required this.clientName,
    required this.clientCompany,
    required this.clientAddress,
    required this.catalog,
    required this.lineItems,
  });

  final String businessName;
  final String owner;
  final String address;
  final String notes;
  final String terms;
  final String clientName;
  final String clientCompany;
  final String clientAddress;
  final List<_SeedItem> catalog;
  final List<_SeedLine> lineItems;
}

_SeedText _seedText(String lang) => switch (lang) {
      'ar' => const _SeedText(
          businessName: 'شركة رويد للتجارة',
          owner: 'محمد رمضان',
          address: 'الرياض، حي العليا، طريق الملك فهد',
          notes: 'شكراً لتعاملكم معنا.',
          terms: 'الدفع خلال 14 يوماً من تاريخ الفاتورة.',
          clientName: 'خالد العتيبي',
          clientCompany: 'مؤسسة الأفق للمقاولات',
          clientAddress: 'جدة، حي الروضة',
          catalog: [
            _SeedItem('i1', 'تصميم موقع إلكتروني', 4500, 'مشروع'),
            _SeedItem('i2', 'استضافة سنوية', 1200, 'سنة'),
            _SeedItem('i3', 'دعم فني شهري', 350, 'شهر'),
          ],
          lineItems: [
            _SeedLine('تصميم موقع إلكتروني - باقة كاملة', 1, 4500, 'مشروع'),
            _SeedLine('استضافة سنوية مع شهادة أمان', 1, 1200, 'سنة'),
            _SeedLine('دعم فني شهري', 3, 350, 'شهر'),
          ],
        ),
      'tr' => const _SeedText(
          businessName: 'Roid Ticaret',
          owner: 'Muhammad Ramadan',
          address: 'İstanbul, Beyoğlu, İstiklal Cd.',
          notes: 'Bizi tercih ettiğiniz için teşekkürler.',
          terms: 'Ödeme, fatura tarihinden itibaren 14 gün içinde yapılır.',
          clientName: 'Halit Öztürk',
          clientCompany: 'Ufuk İnşaat A.Ş.',
          clientAddress: 'İstanbul, Kadıköy',
          catalog: [
            _SeedItem('i1', 'Web sitesi tasarımı', 4500, 'proje'),
            _SeedItem('i2', 'Yıllık barındırma', 1200, 'yıl'),
            _SeedItem('i3', 'Aylık teknik destek', 350, 'ay'),
          ],
          lineItems: [
            _SeedLine('Web sitesi tasarımı - tam paket', 1, 4500, 'proje'),
            _SeedLine('SSL sertifikalı yıllık barındırma', 1, 1200, 'yıl'),
            _SeedLine('Aylık teknik destek', 3, 350, 'ay'),
          ],
        ),
      'de' => const _SeedText(
          businessName: 'Roid Handel',
          owner: 'Muhammad Ramadan',
          address: 'Berlin, Friedrichstraße 12',
          notes: 'Vielen Dank für Ihren Auftrag.',
          terms: 'Zahlbar innerhalb von 14 Tagen nach Rechnungsdatum.',
          clientName: 'Michael Brandt',
          clientCompany: 'Ofoq Bau GmbH',
          clientAddress: 'Berlin, Mitte',
          catalog: [
            _SeedItem('i1', 'Webdesign', 4500, 'Projekt'),
            _SeedItem('i2', 'Jahres-Hosting', 1200, 'Jahr'),
            _SeedItem('i3', 'Monatlicher Support', 350, 'Monat'),
          ],
          lineItems: [
            _SeedLine('Webdesign - Komplettpaket', 1, 4500, 'Projekt'),
            _SeedLine('Jahres-Hosting mit SSL-Zertifikat', 1, 1200, 'Jahr'),
            _SeedLine('Monatlicher technischer Support', 3, 350, 'Monat'),
          ],
        ),
      'es' => const _SeedText(
          businessName: 'Roid Comercio',
          owner: 'Muhammad Ramadan',
          address: 'Madrid, Calle de Alcalá 45',
          notes: 'Gracias por su confianza.',
          terms: 'Pago a 14 días desde la fecha de la factura.',
          clientName: 'Carlos Mendoza',
          clientCompany: 'Ofoq Construcciones S.L.',
          clientAddress: 'Madrid, Chamberí',
          catalog: [
            _SeedItem('i1', 'Diseño web', 4500, 'proyecto'),
            _SeedItem('i2', 'Alojamiento anual', 1200, 'año'),
            _SeedItem('i3', 'Soporte mensual', 350, 'mes'),
          ],
          lineItems: [
            _SeedLine('Diseño web - paquete completo', 1, 4500, 'proyecto'),
            _SeedLine('Alojamiento anual con certificado SSL', 1, 1200, 'año'),
            _SeedLine('Soporte técnico mensual', 3, 350, 'mes'),
          ],
        ),
      'fr' => const _SeedText(
          businessName: 'Roid Commerce',
          owner: 'Muhammad Ramadan',
          address: 'Paris, 12 rue de Rivoli',
          notes: 'Merci pour votre confiance.',
          terms: 'Paiement sous 14 jours à compter de la date de facture.',
          clientName: 'Karim Benali',
          clientCompany: 'Ofoq Construction SARL',
          clientAddress: 'Paris, Bastille',
          catalog: [
            _SeedItem('i1', 'Création de site web', 4500, 'projet'),
            _SeedItem('i2', 'Hébergement annuel', 1200, 'an'),
            _SeedItem('i3', 'Support mensuel', 350, 'mois'),
          ],
          lineItems: [
            _SeedLine('Site web - forfait complet', 1, 4500, 'projet'),
            _SeedLine('Hébergement annuel avec certificat SSL', 1, 1200, 'an'),
            _SeedLine('Support technique mensuel', 3, 350, 'mois'),
          ],
        ),
      'pt' => const _SeedText(
          businessName: 'Roid Comércio',
          owner: 'Muhammad Ramadan',
          address: 'Lisboa, Av. da Liberdade 80',
          notes: 'Obrigado pela preferência.',
          terms: 'Pagamento em 14 dias a contar da data da fatura.',
          clientName: 'Carlos Oliveira',
          clientCompany: 'Ofoq Construções Ltda.',
          clientAddress: 'Lisboa, Alfama',
          catalog: [
            _SeedItem('i1', 'Criação de site', 4500, 'projeto'),
            _SeedItem('i2', 'Hospedagem anual', 1200, 'ano'),
            _SeedItem('i3', 'Suporte mensal', 350, 'mês'),
          ],
          lineItems: [
            _SeedLine('Site - pacote completo', 1, 4500, 'projeto'),
            _SeedLine('Hospedagem anual com certificado SSL', 1, 1200, 'ano'),
            _SeedLine('Suporte técnico mensal', 3, 350, 'mês'),
          ],
        ),
      _ => const _SeedText(
          businessName: 'Roid Tech Trading',
          owner: 'Muhammad Ramadan',
          address: 'Riyadh, Olaya, King Fahd Rd',
          notes: 'Thank you for your business.',
          terms: 'Payment due within 14 days of invoice date.',
          clientName: 'Khaled Al-Otaibi',
          clientCompany: 'Ofoq Contracting Co.',
          clientAddress: 'Jeddah, Al Rawda',
          catalog: [
            _SeedItem('i1', 'Website design', 4500, 'project'),
            _SeedItem('i2', 'Annual hosting', 1200, 'year'),
            _SeedItem('i3', 'Monthly support', 350, 'month'),
          ],
          lineItems: [
            _SeedLine('Website design - full package', 1, 4500, 'project'),
            _SeedLine('Annual hosting with SSL', 1, 1200, 'year'),
            _SeedLine('Monthly technical support', 3, 350, 'month'),
          ],
        ),
    };
