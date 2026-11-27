/// Data models for invoices, estimates, receipts, clients and catalog items.
/// All serialization is hand-written JSON (no codegen) for CI stability.
library;

enum DocType { invoice, estimate, receipt, proforma, purchaseOrder }

enum DocStatus {
  draft,
  sent,
  partiallyPaid,
  paid,
  accepted,
  declined,
  issued,
  cancelled,
}

enum DiscountType { none, percent, amount }

String docTypeKey(DocType t) => t.name;
DocType docTypeFrom(String? v) =>
    DocType.values.firstWhere((t) => t.name == v, orElse: () => DocType.invoice);

DocStatus docStatusFrom(String? v) => DocStatus.values
    .firstWhere((s) => s.name == v, orElse: () => DocStatus.draft);

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Business profile shown as the sender on every document.
class BusinessProfile {
  const BusinessProfile({
    this.name = '',
    this.owner = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.taxId = '',
    this.website = '',
    this.logoPath,
    this.defaultCurrency = 'USD',
    this.defaultTaxRate = 0,
    this.defaultNotes = '',
    this.defaultTerms = '',
    this.defaultDueDays = 14,
    this.defaultPaymentLink = '',
    this.invoicePrefix = 'INV-',
    this.estimatePrefix = 'EST-',
    this.receiptPrefix = 'RCT-',
    this.proformaPrefix = 'PRO-',
    this.poPrefix = 'PO-',
    this.nextInvoiceNumber = 1,
    this.nextEstimateNumber = 1,
    this.nextReceiptNumber = 1,
    this.nextProformaNumber = 1,
    this.nextPoNumber = 1,
    this.templateId = 'classic',
    this.accentColor = 0xFF1B5E20,
    this.pdfLanguage = 'auto',
  });

  final String name;
  final String owner;
  final String email;
  final String phone;
  final String address;
  final String taxId;
  final String website;
  final String? logoPath;
  final String defaultCurrency;
  final double defaultTaxRate;
  final String defaultNotes;
  final String defaultTerms;
  final String defaultPaymentLink;
  final int defaultDueDays;
  final String invoicePrefix;
  final String estimatePrefix;
  final String receiptPrefix;
  final String proformaPrefix;
  final String poPrefix;
  final int nextInvoiceNumber;
  final int nextEstimateNumber;
  final int nextReceiptNumber;
  final int nextProformaNumber;
  final int nextPoNumber;
  final String templateId;
  final int accentColor;

  /// 'auto' (follow app language), 'en' or 'ar'.
  final String pdfLanguage;

  BusinessProfile copyWith({
    String? name,
    String? owner,
    String? email,
    String? phone,
    String? address,
    String? taxId,
    String? website,
    String? Function()? logoPath,
    String? defaultCurrency,
    double? defaultTaxRate,
    String? defaultNotes,
    String? defaultTerms,
    String? defaultPaymentLink,
    int? defaultDueDays,
    String? invoicePrefix,
    String? estimatePrefix,
    String? receiptPrefix,
    String? proformaPrefix,
    String? poPrefix,
    int? nextInvoiceNumber,
    int? nextEstimateNumber,
    int? nextReceiptNumber,
    int? nextProformaNumber,
    int? nextPoNumber,
    String? templateId,
    int? accentColor,
    String? pdfLanguage,
  }) =>
      BusinessProfile(
        name: name ?? this.name,
        owner: owner ?? this.owner,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        taxId: taxId ?? this.taxId,
        website: website ?? this.website,
        logoPath: logoPath != null ? logoPath() : this.logoPath,
        defaultCurrency: defaultCurrency ?? this.defaultCurrency,
        defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
        defaultNotes: defaultNotes ?? this.defaultNotes,
        defaultTerms: defaultTerms ?? this.defaultTerms,
        defaultPaymentLink: defaultPaymentLink ?? this.defaultPaymentLink,
        defaultDueDays: defaultDueDays ?? this.defaultDueDays,
        invoicePrefix: invoicePrefix ?? this.invoicePrefix,
        estimatePrefix: estimatePrefix ?? this.estimatePrefix,
        receiptPrefix: receiptPrefix ?? this.receiptPrefix,
        nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
        nextEstimateNumber: nextEstimateNumber ?? this.nextEstimateNumber,
        nextReceiptNumber: nextReceiptNumber ?? this.nextReceiptNumber,
        proformaPrefix: proformaPrefix ?? this.proformaPrefix,
        poPrefix: poPrefix ?? this.poPrefix,
        nextProformaNumber: nextProformaNumber ?? this.nextProformaNumber,
        nextPoNumber: nextPoNumber ?? this.nextPoNumber,
        templateId: templateId ?? this.templateId,
        accentColor: accentColor ?? this.accentColor,
        pdfLanguage: pdfLanguage ?? this.pdfLanguage,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'owner': owner,
        'email': email,
        'phone': phone,
        'address': address,
        'taxId': taxId,
        'website': website,
        'logoPath': logoPath,
        'defaultCurrency': defaultCurrency,
        'defaultTaxRate': defaultTaxRate,
        'defaultNotes': defaultNotes,
        'defaultTerms': defaultTerms,
        'defaultPaymentLink': defaultPaymentLink,
        'defaultDueDays': defaultDueDays,
        'invoicePrefix': invoicePrefix,
        'estimatePrefix': estimatePrefix,
        'receiptPrefix': receiptPrefix,
        'nextInvoiceNumber': nextInvoiceNumber,
        'nextEstimateNumber': nextEstimateNumber,
        'nextReceiptNumber': nextReceiptNumber,
        'proformaPrefix': proformaPrefix,
        'poPrefix': poPrefix,
        'nextProformaNumber': nextProformaNumber,
        'nextPoNumber': nextPoNumber,
        'templateId': templateId,
        'accentColor': accentColor,
        'pdfLanguage': pdfLanguage,
      };

  factory BusinessProfile.fromJson(Map<String, dynamic> j) => BusinessProfile(
        name: (j['name'] as String?) ?? '',
        owner: (j['owner'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        address: (j['address'] as String?) ?? '',
        taxId: (j['taxId'] as String?) ?? '',
        website: (j['website'] as String?) ?? '',
        logoPath: j['logoPath'] as String?,
        defaultCurrency: (j['defaultCurrency'] as String?) ?? 'USD',
        defaultTaxRate: (j['defaultTaxRate'] as num?)?.toDouble() ?? 0,
        defaultNotes: (j['defaultNotes'] as String?) ?? '',
        defaultTerms: (j['defaultTerms'] as String?) ?? '',
        defaultPaymentLink: (j['defaultPaymentLink'] as String?) ?? '',
        defaultDueDays: (j['defaultDueDays'] as int?) ?? 14,
        invoicePrefix: (j['invoicePrefix'] as String?) ?? 'INV-',
        estimatePrefix: (j['estimatePrefix'] as String?) ?? 'EST-',
        receiptPrefix: (j['receiptPrefix'] as String?) ?? 'RCT-',
        proformaPrefix: (j['proformaPrefix'] as String?) ?? 'PRO-',
        poPrefix: (j['poPrefix'] as String?) ?? 'PO-',
        nextInvoiceNumber: (j['nextInvoiceNumber'] as int?) ?? 1,
        nextEstimateNumber: (j['nextEstimateNumber'] as int?) ?? 1,
        nextReceiptNumber: (j['nextReceiptNumber'] as int?) ?? 1,
        nextProformaNumber: (j['nextProformaNumber'] as int?) ?? 1,
        nextPoNumber: (j['nextPoNumber'] as int?) ?? 1,
        templateId: (j['templateId'] as String?) ?? 'classic',
        accentColor: (j['accentColor'] as int?) ?? 0xFF1B5E20,
        pdfLanguage: (j['pdfLanguage'] as String?) ?? 'auto',
      );
}

class Client {
  const Client({
    required this.id,
    this.name = '',
    this.company = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.notes = '',
    this.createdAt = '',
  });

  final String id;
  final String name;
  final String company;
  final String email;
  final String phone;
  final String address;
  final String notes;
  final String createdAt;

  String get displayName => name.isNotEmpty ? name : company;

  Client copyWith({
    String? name,
    String? company,
    String? email,
    String? phone,
    String? address,
    String? notes,
  }) =>
      Client(
        id: id,
        name: name ?? this.name,
        company: company ?? this.company,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'company': company,
        'email': email,
        'phone': phone,
        'address': address,
        'notes': notes,
        'createdAt': createdAt,
      };

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        id: (j['id'] as String?) ?? '',
        name: (j['name'] as String?) ?? '',
        company: (j['company'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        address: (j['address'] as String?) ?? '',
        notes: (j['notes'] as String?) ?? '',
        createdAt: (j['createdAt'] as String?) ?? '',
      );
}

class CatalogItem {
  const CatalogItem({
    required this.id,
    this.name = '',
    this.description = '',
    this.unitPrice = 0,
    this.unit = '',
  });

  final String id;
  final String name;
  final String description;
  final double unitPrice;
  final String unit;

  CatalogItem copyWith({
    String? name,
    String? description,
    double? unitPrice,
    String? unit,
  }) =>
      CatalogItem(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        unitPrice: unitPrice ?? this.unitPrice,
        unit: unit ?? this.unit,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'unitPrice': unitPrice,
        'unit': unit,
      };

  factory CatalogItem.fromJson(Map<String, dynamic> j) => CatalogItem(
        id: (j['id'] as String?) ?? '',
        name: (j['name'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
        unit: (j['unit'] as String?) ?? '',
      );
}

class LineItem {
  const LineItem({
    this.description = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.unit = '',
    this.taxRate,
    this.imagePath,
  });

  final String description;
  final double quantity;
  final double unitPrice;
  final String unit;

  /// Per-line tax rate in percent. Null inherits the document-level rate.
  final double? taxRate;

  /// Optional photo of the item, stored in the app documents directory.
  final String? imagePath;

  double get total => quantity * unitPrice;

  LineItem copyWith({
    String? description,
    double? quantity,
    double? unitPrice,
    String? unit,
    double? taxRate,
    String? imagePath,
  }) =>
      LineItem(
        description: description ?? this.description,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        unit: unit ?? this.unit,
        taxRate: taxRate ?? this.taxRate,
        imagePath: imagePath ?? this.imagePath,
      );

  Map<String, dynamic> toJson() => {
        'description': description,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'unit': unit,
        if (taxRate != null) 'taxRate': taxRate,
        if (imagePath != null) 'imagePath': imagePath,
      };

  factory LineItem.fromJson(Map<String, dynamic> j) => LineItem(
        description: (j['description'] as String?) ?? '',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1,
        unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
        unit: (j['unit'] as String?) ?? '',
        taxRate: (j['taxRate'] as num?)?.toDouble(),
        imagePath: j['imagePath'] as String?,
      );
}

/// How often a recurring invoice rule fires.
enum RecurringFrequency { weekly, monthly, yearly }

RecurringFrequency recurringFrequencyFrom(String? v) =>
    RecurringFrequency.values.firstWhere((f) => f.name == v,
        orElse: () => RecurringFrequency.monthly);

/// A rule that auto-creates a draft invoice from a template document.
class RecurringRule {
  const RecurringRule({
    required this.id,
    required this.template,
    required this.frequency,
    required this.nextRun,
    this.active = true,
  });

  final String id;

  /// Snapshot of the invoice to recreate (type is always invoice).
  final InvoiceDocument template;
  final RecurringFrequency frequency;

  /// Next issue date (yyyy-MM-dd).
  final String nextRun;
  final bool active;

  RecurringRule copyWith({
    String? nextRun,
    bool? active,
  }) =>
      RecurringRule(
        id: id,
        template: template,
        frequency: frequency,
        nextRun: nextRun ?? this.nextRun,
        active: active ?? this.active,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'template': template.toJson(),
        'frequency': frequency.name,
        'nextRun': nextRun,
        'active': active,
      };

  factory RecurringRule.fromJson(Map<String, dynamic> j) => RecurringRule(
        id: (j['id'] as String?) ?? '',
        template:
            InvoiceDocument.fromJson(Map<String, dynamic>.from(j['template'] as Map)),
        frequency: recurringFrequencyFrom(j['frequency'] as String?),
        nextRun: (j['nextRun'] as String?) ?? '',
        active: (j['active'] as bool?) ?? true,
      );

  /// Advance [nextRun] by one frequency step past [from] (yyyy-MM-dd).
  static String step(String fromDateKey, RecurringFrequency f) {
    final d = parseDateKey(fromDateKey);
    final next = switch (f) {
      RecurringFrequency.weekly => d.add(const Duration(days: 7)),
      RecurringFrequency.monthly =>
        DateTime(d.year, d.month + 1, d.day > 28 ? 28 : d.day),
      RecurringFrequency.yearly =>
        DateTime(d.year + 1, d.month, d.day > 28 ? 28 : d.day),
    };
    return dateKey(next);
  }
}

/// An invoice, estimate (quote) or receipt.
class InvoiceDocument {
  const InvoiceDocument({
    required this.id,
    required this.type,
    this.number = '',
    this.clientId,
    this.clientName = '',
    this.clientCompany = '',
    this.clientEmail = '',
    this.clientPhone = '',
    this.clientAddress = '',
    this.issueDate = '',
    this.dueDate = '',
    this.currency = 'USD',
    this.items = const [],
    this.discountType = DiscountType.none,
    this.discountValue = 0,
    this.taxRate = 0,
    this.shipping = 0,
    this.amountPaid = 0,
    this.notes = '',
    this.terms = '',
    this.paymentLink = '',
    this.signaturePath = '',
    this.status = DocStatus.draft,
    this.linkedDocId,
    this.createdAt = '',
    this.updatedAt = '',
  });

  final String id;
  final DocType type;
  final String number;
  final String? clientId;

  // Snapshot of client data at issue time (survives client edits/deletes).
  final String clientName;
  final String clientCompany;
  final String clientEmail;
  final String clientPhone;
  final String clientAddress;

  final String issueDate;
  final String dueDate;
  final String currency;
  final List<LineItem> items;
  final DiscountType discountType;
  final double discountValue;
  final double taxRate;
  final double shipping;
  final double amountPaid;
  final String notes;
  final String terms;

  /// Optional online-payment URL printed on the PDF (user-pasted).
  final String paymentLink;

  /// Local PNG path of the captured client signature (empty = none).
  final String signaturePath;
  final DocStatus status;

  /// estimate -> invoice it was converted to; receipt -> invoice it settles.
  final String? linkedDocId;
  final String createdAt;
  final String updatedAt;

  double get subtotal => items.fold(0.0, (s, i) => s + i.total);

  double get discountAmount => switch (discountType) {
        DiscountType.none => 0,
        DiscountType.percent => subtotal * discountValue / 100,
        DiscountType.amount =>
          discountValue > subtotal ? subtotal : discountValue,
      };

  double get taxable => subtotal - discountAmount;

  /// True when at least one line carries its own tax rate.
  bool get hasPerLineTax => items.any((i) => i.taxRate != null);

  /// Effective tax rate for a line: its own rate, else the document rate.
  double taxRateFor(LineItem item) => item.taxRate ?? taxRate;

  double get taxAmount {
    if (hasPerLineTax) {
      var sum = 0.0;
      for (final item in items) {
        sum += item.total * taxRateFor(item) / 100;
      }
      // Document discount reduces the tax base proportionally.
      if (subtotal > 0 && discountAmount > 0) {
        sum *= (subtotal - discountAmount) / subtotal;
      }
      return sum;
    }
    return taxable * taxRate / 100;
  }
  double get total => taxable + taxAmount + shipping;
  double get balanceDue => total - amountPaid;

  bool get isOverdue =>
      type == DocType.invoice &&
      dueDate.isNotEmpty &&
      status != DocStatus.paid &&
      status != DocStatus.cancelled &&
      parseDateKey(dueDate).isBefore(DateTime.now());

  InvoiceDocument copyWith({
    DocType? type,
    String? number,
    String? Function()? clientId,
    String? clientName,
    String? clientCompany,
    String? clientEmail,
    String? clientPhone,
    String? clientAddress,
    String? issueDate,
    String? dueDate,
    String? currency,
    List<LineItem>? items,
    DiscountType? discountType,
    double? discountValue,
    double? taxRate,
    double? shipping,
    double? amountPaid,
    String? notes,
    String? terms,
    String? paymentLink,
    String? signaturePath,
    DocStatus? status,
    String? Function()? linkedDocId,
    String? updatedAt,
  }) =>
      InvoiceDocument(
        id: id,
        type: type ?? this.type,
        number: number ?? this.number,
        clientId: clientId != null ? clientId() : this.clientId,
        clientName: clientName ?? this.clientName,
        clientCompany: clientCompany ?? this.clientCompany,
        clientEmail: clientEmail ?? this.clientEmail,
        clientPhone: clientPhone ?? this.clientPhone,
        clientAddress: clientAddress ?? this.clientAddress,
        issueDate: issueDate ?? this.issueDate,
        dueDate: dueDate ?? this.dueDate,
        currency: currency ?? this.currency,
        items: items ?? this.items,
        discountType: discountType ?? this.discountType,
        discountValue: discountValue ?? this.discountValue,
        taxRate: taxRate ?? this.taxRate,
        shipping: shipping ?? this.shipping,
        amountPaid: amountPaid ?? this.amountPaid,
        notes: notes ?? this.notes,
        terms: terms ?? this.terms,
        paymentLink: paymentLink ?? this.paymentLink,
        signaturePath: signaturePath ?? this.signaturePath,
        status: status ?? this.status,
        linkedDocId: linkedDocId != null ? linkedDocId() : this.linkedDocId,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'number': number,
        'clientId': clientId,
        'clientName': clientName,
        'clientCompany': clientCompany,
        'clientEmail': clientEmail,
        'clientPhone': clientPhone,
        'clientAddress': clientAddress,
        'issueDate': issueDate,
        'dueDate': dueDate,
        'currency': currency,
        'items': items.map((i) => i.toJson()).toList(),
        'discountType': discountType.name,
        'discountValue': discountValue,
        'taxRate': taxRate,
        'shipping': shipping,
        'amountPaid': amountPaid,
        'notes': notes,
        'terms': terms,
        'paymentLink': paymentLink,
        'signaturePath': signaturePath,
        'status': status.name,
        'linkedDocId': linkedDocId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory InvoiceDocument.fromJson(Map<String, dynamic> j) => InvoiceDocument(
        id: (j['id'] as String?) ?? '',
        type: docTypeFrom(j['type'] as String?),
        number: (j['number'] as String?) ?? '',
        clientId: j['clientId'] as String?,
        clientName: (j['clientName'] as String?) ?? '',
        clientCompany: (j['clientCompany'] as String?) ?? '',
        clientEmail: (j['clientEmail'] as String?) ?? '',
        clientPhone: (j['clientPhone'] as String?) ?? '',
        clientAddress: (j['clientAddress'] as String?) ?? '',
        issueDate: (j['issueDate'] as String?) ?? '',
        dueDate: (j['dueDate'] as String?) ?? '',
        currency: (j['currency'] as String?) ?? 'USD',
        items: ((j['items'] as List?) ?? const [])
            .map((e) => LineItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        discountType: DiscountType.values.firstWhere(
            (t) => t.name == j['discountType'],
            orElse: () => DiscountType.none),
        discountValue: (j['discountValue'] as num?)?.toDouble() ?? 0,
        taxRate: (j['taxRate'] as num?)?.toDouble() ?? 0,
        shipping: (j['shipping'] as num?)?.toDouble() ?? 0,
        amountPaid: (j['amountPaid'] as num?)?.toDouble() ?? 0,
        notes: (j['notes'] as String?) ?? '',
        terms: (j['terms'] as String?) ?? '',
        paymentLink: (j['paymentLink'] as String?) ?? '',
        signaturePath: (j['signaturePath'] as String?) ?? '',
        status: docStatusFrom(j['status'] as String?),
        linkedDocId: j['linkedDocId'] as String?,
        createdAt: (j['createdAt'] as String?) ?? '',
        updatedAt: (j['updatedAt'] as String?) ?? '',
      );
}
