import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../notifications/reminder_service.dart';

/// Root application state: everything the app stores, in one JSON document.
class AppState {
  const AppState({
    this.business = const BusinessProfile(),
    this.clients = const [],
    this.catalog = const [],
    this.documents = const [],
    this.recurringRules = const [],
    this.localeCode = 'system',
    this.themeCode = 'system',
    this.onboardingDone = false,
    this.remindersEnabled = false,
  });

  final BusinessProfile business;
  final List<Client> clients;
  final List<CatalogItem> catalog;
  final List<InvoiceDocument> documents;
  final List<RecurringRule> recurringRules;
  final String localeCode;
  final String themeCode;
  final bool onboardingDone;
  final bool remindersEnabled;

  AppState copyWith({
    BusinessProfile? business,
    List<Client>? clients,
    List<CatalogItem>? catalog,
    List<InvoiceDocument>? documents,
    List<RecurringRule>? recurringRules,
    String? localeCode,
    String? themeCode,
    bool? onboardingDone,
    bool? remindersEnabled,
  }) => AppState(
    business: business ?? this.business,
    clients: clients ?? this.clients,
    catalog: catalog ?? this.catalog,
    documents: documents ?? this.documents,
    recurringRules: recurringRules ?? this.recurringRules,
    localeCode: localeCode ?? this.localeCode,
    themeCode: themeCode ?? this.themeCode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
  );

  Map<String, dynamic> toJson() => {
    'schema': 1,
    'business': business.toJson(),
    'clients': clients.map((c) => c.toJson()).toList(),
    'catalog': catalog.map((i) => i.toJson()).toList(),
    'documents': documents.map((d) => d.toJson()).toList(),
    'recurringRules': recurringRules.map((r) => r.toJson()).toList(),
    'locale': localeCode,
    'theme': themeCode,
    'onboardingDone': onboardingDone,
    'remindersEnabled': remindersEnabled,
  };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
    business: j['business'] is Map
        ? BusinessProfile.fromJson(
            Map<String, dynamic>.from(j['business'] as Map),
          )
        : const BusinessProfile(),
    clients: ((j['clients'] as List?) ?? const [])
        .map((e) => Client.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    catalog: ((j['catalog'] as List?) ?? const [])
        .map((e) => CatalogItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    documents: ((j['documents'] as List?) ?? const [])
        .map(
          (e) => InvoiceDocument.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
    recurringRules: ((j['recurringRules'] as List?) ?? const [])
        .map((e) => RecurringRule.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    localeCode: (j['locale'] as String?) ?? 'system',
    themeCode: (j['theme'] as String?) ?? 'system',
    onboardingDone: (j['onboardingDone'] as bool?) ?? false,
    remindersEnabled: (j['remindersEnabled'] as bool?) ?? false,
  );
}

/// Loads the persisted state from disk before runApp.
Future<AppState> loadInitialState() async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/invoice_data.json');
    if (!file.existsSync()) return const AppState();
    final raw = await file.readAsString();
    return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    debugPrint('State load failed, starting empty: $e');
    return const AppState();
  }
}

final initialStateProvider = Provider<AppState>(
  (ref) => throw UnimplementedError('initialStateProvider must be overridden'),
);

class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.read(initialStateProvider);

  Future<void> _persist(AppState s) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/invoice_data.json');
      await file.writeAsString(jsonEncode(s.toJson()));
    } catch (e) {
      debugPrint('State save failed: $e');
    }
  }

  void _set(AppState s) {
    state = s;
    _persist(s);
    _syncReminders(s);
  }

  /// Reschedule local due-date reminders after any state change.
  /// Fire-and-forget: reminders never block the UI.
  void _syncReminders(AppState s) {
    if (!s.remindersEnabled) return;
    final code = s.localeCode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
        : s.localeCode;
    ReminderService.instance.syncDocs(s.documents, Strings(code));
  }

  void setRemindersEnabled(bool enabled) =>
      _set(state.copyWith(remindersEnabled: enabled));

  String _newId() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
      (state.documents.length + state.clients.length).toRadixString(36);

  // ── Preferences ──
  void setLocale(String code) => _set(state.copyWith(localeCode: code));
  void setTheme(String code) => _set(state.copyWith(themeCode: code));
  void completeOnboarding() => _set(state.copyWith(onboardingDone: true));

  // ── Business profile ──
  void saveBusiness(BusinessProfile profile) =>
      _set(state.copyWith(business: profile, onboardingDone: true));

  // ── Clients ──
  Client saveClient(Client client) {
    final withId = client.id.isEmpty
        ? Client(
            id: _newId(),
            name: client.name,
            company: client.company,
            email: client.email,
            phone: client.phone,
            address: client.address,
            notes: client.notes,
            createdAt: dateKey(DateTime.now()),
          )
        : client;
    final list = [...state.clients];
    final idx = list.indexWhere((c) => c.id == withId.id);
    if (idx >= 0) {
      list[idx] = withId;
    } else {
      list.add(withId);
    }
    _set(state.copyWith(clients: list));
    return withId;
  }

  void deleteClient(String id) => _set(
    state.copyWith(clients: state.clients.where((c) => c.id != id).toList()),
  );

  // ── Catalog ──
  CatalogItem saveCatalogItem(CatalogItem item) {
    final withId = item.id.isEmpty
        ? CatalogItem(
            id: _newId(),
            name: item.name,
            description: item.description,
            unitPrice: item.unitPrice,
            unit: item.unit,
          )
        : item;
    final list = [...state.catalog];
    final idx = list.indexWhere((i) => i.id == withId.id);
    if (idx >= 0) {
      list[idx] = withId;
    } else {
      list.add(withId);
    }
    _set(state.copyWith(catalog: list));
    return withId;
  }

  void deleteCatalogItem(String id) => _set(
    state.copyWith(catalog: state.catalog.where((i) => i.id != id).toList()),
  );

  // ── Documents ──

  /// Allocates the next number for [type] and bumps the counter.
  String allocateNumber(DocType type) {
    final b = state.business;
    final (prefix, n) = switch (type) {
      DocType.invoice => (b.invoicePrefix, b.nextInvoiceNumber),
      DocType.estimate => (b.estimatePrefix, b.nextEstimateNumber),
      DocType.receipt => (b.receiptPrefix, b.nextReceiptNumber),
      DocType.proforma => (b.proformaPrefix, b.nextProformaNumber),
      DocType.purchaseOrder => (b.poPrefix, b.nextPoNumber),
    };
    final next = switch (type) {
      DocType.invoice => b.copyWith(nextInvoiceNumber: n + 1),
      DocType.estimate => b.copyWith(nextEstimateNumber: n + 1),
      DocType.receipt => b.copyWith(nextReceiptNumber: n + 1),
      DocType.proforma => b.copyWith(nextProformaNumber: n + 1),
      DocType.purchaseOrder => b.copyWith(nextPoNumber: n + 1),
    };
    _set(state.copyWith(business: next));
    return '$prefix${n.toString().padLeft(4, '0')}';
  }

  InvoiceDocument saveDocument(InvoiceDocument doc) {
    final withId = doc.id.isEmpty
        ? InvoiceDocument(
            id: _newId(),
            type: doc.type,
            number: doc.number,
            clientId: doc.clientId,
            clientName: doc.clientName,
            clientCompany: doc.clientCompany,
            clientEmail: doc.clientEmail,
            clientPhone: doc.clientPhone,
            clientAddress: doc.clientAddress,
            issueDate: doc.issueDate,
            dueDate: doc.dueDate,
            currency: doc.currency,
            items: doc.items,
            discountType: doc.discountType,
            discountValue: doc.discountValue,
            taxRate: doc.taxRate,
            shipping: doc.shipping,
            amountPaid: doc.amountPaid,
            notes: doc.notes,
            terms: doc.terms,
            status: doc.status,
            linkedDocId: doc.linkedDocId,
            createdAt: dateKey(DateTime.now()),
            updatedAt: dateKey(DateTime.now()),
          )
        : doc.copyWith(updatedAt: dateKey(DateTime.now()));
    final list = [...state.documents];
    final idx = list.indexWhere((d) => d.id == withId.id);
    if (idx >= 0) {
      list[idx] = withId;
    } else {
      list.insert(0, withId);
    }
    _set(state.copyWith(documents: list));
    return withId;
  }

  void deleteDocument(String id) => _set(
    state.copyWith(
      documents: state.documents.where((d) => d.id != id).toList(),
    ),
  );

  // ── Recurring invoices ──

  RecurringRule saveRecurringRule(RecurringRule rule) {
    final withId = rule.id.isEmpty
        ? RecurringRule(
            id: _newId(),
            template: rule.template,
            frequency: rule.frequency,
            nextRun: rule.nextRun,
            active: rule.active,
          )
        : rule;
    final list = [...state.recurringRules];
    final idx = list.indexWhere((r) => r.id == withId.id);
    if (idx >= 0) {
      list[idx] = withId;
    } else {
      list.add(withId);
    }
    _set(state.copyWith(recurringRules: list));
    return withId;
  }

  void deleteRecurringRule(String id) => _set(
    state.copyWith(
      recurringRules: state.recurringRules.where((r) => r.id != id).toList(),
    ),
  );

  /// Creates draft invoices for every active rule whose nextRun is due
  /// (today or in the past), then advances the rule. Called on app start
  /// so invoices are ready before the billing day is forgotten.
  void processRecurring({DateTime? now}) {
    final today = dateKey(now ?? DateTime.now());
    var changed = false;
    final rules = [...state.recurringRules];
    for (var i = 0; i < rules.length; i++) {
      var rule = rules[i];
      while (rule.active &&
          rule.nextRun.isNotEmpty &&
          rule.nextRun.compareTo(today) <= 0) {
        final t = rule.template;
        final issue = rule.nextRun;
        final due = dateKey(
          parseDateKey(issue)
              .add(Duration(days: state.business.defaultDueDays)),
        );
        saveDocument(
          InvoiceDocument(
            id: '',
            type: DocType.invoice,
            number: allocateNumber(DocType.invoice),
            clientId: t.clientId,
            clientName: t.clientName,
            clientCompany: t.clientCompany,
            clientEmail: t.clientEmail,
            clientPhone: t.clientPhone,
            clientAddress: t.clientAddress,
            issueDate: issue,
            dueDate: due,
            currency: t.currency,
            items: t.items,
            discountType: t.discountType,
            discountValue: t.discountValue,
            taxRate: t.taxRate,
            shipping: t.shipping,
            notes: t.notes,
            terms: t.terms,
          ),
        );
        rule = rule.copyWith(
          nextRun: RecurringRule.step(rule.nextRun, rule.frequency),
        );
        changed = true;
      }
      rules[i] = rule;
    }
    if (changed) _set(state.copyWith(recurringRules: rules));
  }

  void setDocStatus(String id, DocStatus status) {
    final doc = state.documents.where((d) => d.id == id).firstOrNull;
    if (doc == null) return;
    saveDocument(doc.copyWith(status: status));
  }

  void recordPayment(String id, double amount) {
    final doc = state.documents.where((d) => d.id == id).firstOrNull;
    // A draft is not owed by anyone yet, so it cannot take money.
    if (doc == null || doc.status == DocStatus.draft) return;
    final paid = doc.amountPaid + amount;
    final status = paid >= doc.total - 0.0001
        ? DocStatus.paid
        : DocStatus.partiallyPaid;
    saveDocument(doc.copyWith(amountPaid: paid, status: status));
  }

  /// Converts an estimate to a new invoice, copying all content.
  InvoiceDocument convertEstimateToInvoice(String estimateId) {
    final est = state.documents.where((d) => d.id == estimateId).firstOrNull;
    if (est == null ||
        (est.type != DocType.estimate && est.type != DocType.proforma)) {
      throw StateError('Not an estimate or proforma');
    }
    final number = allocateNumber(DocType.invoice);
    final invoice = InvoiceDocument(
      id: '',
      type: DocType.invoice,
      number: number,
      clientId: est.clientId,
      clientName: est.clientName,
      clientCompany: est.clientCompany,
      clientEmail: est.clientEmail,
      clientPhone: est.clientPhone,
      clientAddress: est.clientAddress,
      issueDate: dateKey(DateTime.now()),
      dueDate: dateKey(
        DateTime.now().add(Duration(days: state.business.defaultDueDays)),
      ),
      currency: est.currency,
      items: est.items,
      discountType: est.discountType,
      discountValue: est.discountValue,
      taxRate: est.taxRate,
      shipping: est.shipping,
      notes: est.notes,
      terms: est.terms,
      status: DocStatus.draft,
      linkedDocId: est.id,
    );
    final saved = saveDocument(invoice);
    saveDocument(
      est.copyWith(status: DocStatus.accepted, linkedDocId: () => saved.id),
    );
    return saved;
  }

  /// Issues a receipt for a paid invoice.
  InvoiceDocument issueReceipt(String invoiceId) {
    final inv = state.documents.where((d) => d.id == invoiceId).firstOrNull;
    if (inv == null || inv.type != DocType.invoice) {
      throw StateError('Not an invoice');
    }
    final number = allocateNumber(DocType.receipt);
    final receipt = InvoiceDocument(
      id: '',
      type: DocType.receipt,
      number: number,
      clientId: inv.clientId,
      clientName: inv.clientName,
      clientCompany: inv.clientCompany,
      clientEmail: inv.clientEmail,
      clientPhone: inv.clientPhone,
      clientAddress: inv.clientAddress,
      issueDate: dateKey(DateTime.now()),
      currency: inv.currency,
      items: inv.items,
      discountType: inv.discountType,
      discountValue: inv.discountValue,
      taxRate: inv.taxRate,
      shipping: inv.shipping,
      amountPaid: inv.total,
      notes: inv.notes,
      status: DocStatus.issued,
      linkedDocId: inv.id,
    );
    return saveDocument(receipt);
  }

  // ── Backup ──
  String exportJson() =>
      const JsonEncoder.withIndent('  ').convert(state.toJson());

  Future<bool> importJson(String raw) async {
    try {
      final decoded = AppState.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      _set(decoded);
      return true;
    } catch (e) {
      debugPrint('Import failed: $e');
      return false;
    }
  }
}

final appProvider = NotifierProvider<AppController, AppState>(
  AppController.new,
);

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

// ── Derived selectors ──

/// Outstanding balance across unpaid invoices.
double outstandingTotal(AppState s) => s.documents
    .where(
      (d) =>
          d.type == DocType.invoice &&
          d.status != DocStatus.paid &&
          d.status != DocStatus.cancelled &&
          d.status != DocStatus.draft,
    )
    .fold(0.0, (sum, d) => sum + d.balanceDue);

double overdueTotal(AppState s) => s.documents
    .where((d) => d.isOverdue)
    .fold(0.0, (sum, d) => sum + d.balanceDue);

double paidThisMonth(AppState s) {
  final now = DateTime.now();
  final prefix =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  return s.documents
      .where(
        (d) =>
            d.type == DocType.invoice &&
            d.amountPaid > 0 &&
            d.updatedAt.startsWith(prefix),
      )
      .fold(0.0, (sum, d) => sum + d.amountPaid);
}

int draftCount(AppState s) =>
    s.documents.where((d) => d.status == DocStatus.draft).length;

List<InvoiceDocument> documentsForClient(AppState s, String clientId) =>
    s.documents.where((d) => d.clientId == clientId).toList();
