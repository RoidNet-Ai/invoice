import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';

import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/store/app_store.dart';
import 'signature_pad.dart';
import '../../core/utils/ext.dart';

/// Editor for invoices, estimates and receipts. Creates or edits a document.
class DocumentEditorPage extends ConsumerStatefulWidget {
  const DocumentEditorPage({
    super.key,
    this.docType = DocType.invoice,
    this.docId,
  });

  final DocType docType;
  final String? docId;

  @override
  ConsumerState<DocumentEditorPage> createState() => _DocumentEditorPageState();
}

class _DocumentEditorPageState extends ConsumerState<DocumentEditorPage> {
  late DocType _type;
  String? _docId;
  String? _clientId;
  final _clientName = TextEditingController();
  final _clientCompany = TextEditingController();
  final _clientEmail = TextEditingController();
  final _clientPhone = TextEditingController();
  final _clientAddress = TextEditingController();
  final _number = TextEditingController();
  final _notes = TextEditingController();
  final _terms = TextEditingController();
  final _paymentLink = TextEditingController();
  String _signaturePath = '';
  final _taxRate = TextEditingController();
  final _shipping = TextEditingController();
  final _discountValue = TextEditingController();
  DiscountType _discountType = DiscountType.none;
  String _currency = 'USD';
  String _issueDate = dateKey(DateTime.now());
  String _dueDate = '';
  DocStatus _status = DocStatus.draft;
  double _amountPaid = 0;
  String? _linkedDocId;
  String _createdAt = '';
  List<_EditableItem> _items = [_EditableItem()];
  bool _numberAllocated = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _type = widget.docType;
    _docId = widget.docId;
  }

  @override
  void dispose() {
    for (final c in [
      _clientName,
      _clientCompany,
      _clientEmail,
      _clientPhone,
      _clientAddress,
      _number,
      _notes,
      _terms,
      _paymentLink,
      _taxRate,
      _shipping,
      _discountValue,
    ]) {
      c.dispose();
    }
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  void _loadOnce(AppState app) {
    if (_loaded) return;
    _loaded = true;
    final existing = _docId == null
        ? null
        : app.documents.where((d) => d.id == _docId).firstOrNullOrEmpty;
    if (existing != null) {
      _type = existing.type;
      _clientId = existing.clientId;
      _clientName.text = existing.clientName;
      _clientCompany.text = existing.clientCompany;
      _clientEmail.text = existing.clientEmail;
      _clientPhone.text = existing.clientPhone;
      _clientAddress.text = existing.clientAddress;
      _number.text = existing.number;
      _numberAllocated = true;
      _notes.text = existing.notes;
      _terms.text = existing.terms;
      _paymentLink.text = existing.paymentLink;
      _signaturePath = existing.signaturePath;
      _taxRate.text = existing.taxRate == 0 ? '' : existing.taxRate.toString();
      _shipping.text = existing.shipping == 0
          ? ''
          : existing.shipping.toString();
      _discountType = existing.discountType;
      _discountValue.text = existing.discountValue == 0
          ? ''
          : existing.discountValue.toString();
      _currency = existing.currency;
      _issueDate = existing.issueDate;
      _dueDate = existing.dueDate;
      _status = existing.status;
      _amountPaid = existing.amountPaid;
      _linkedDocId = existing.linkedDocId;
      _createdAt = existing.createdAt;
      for (final i in _items) {
        i.dispose();
      }
      final lang = Localizations.localeOf(context).languageCode;
      _items = existing.items.isEmpty
          ? [_EditableItem()]
          : existing.items.map((i) => _EditableItem.from(i, lang)).toList();
    } else {
      _currency = app.business.defaultCurrency;
      _taxRate.text = app.business.defaultTaxRate == 0
          ? ''
          : app.business.defaultTaxRate.toString();
      _notes.text = app.business.defaultNotes;
      _terms.text = app.business.defaultTerms;
      _paymentLink.text = app.business.defaultPaymentLink;
      if (_type == DocType.invoice) {
        _dueDate = dateKey(
          DateTime.now().add(Duration(days: app.business.defaultDueDays)),
        );
      }
    }
  }

  double get _subtotal => _items.fold(0.0, (s, i) => s + i.total);

  double get _discountAmount => switch (_discountType) {
    DiscountType.none => 0,
    DiscountType.percent =>
      _subtotal * (double.tryParse(_discountValue.text) ?? 0) / 100,
    DiscountType.amount => (double.tryParse(_discountValue.text) ?? 0).clamp(
      0,
      _subtotal,
    ),
  };

  /// Tax with per-line rates: each line uses its own rate when set,
  /// otherwise the document rate. Discount scales the tax base.
  double get _taxAmount {
    final docRate = double.tryParse(_taxRate.text) ?? 0;
    if (_items.any((i) => i.tax.text.trim().isNotEmpty)) {
      var sum = 0.0;
      for (final i in _items) {
        final r = i.tax.text.trim().isEmpty
            ? docRate
            : double.tryParse(i.tax.text) ?? 0;
        sum += i.total * r / 100;
      }
      if (_subtotal > 0 && _discountAmount > 0) {
        sum *= (_subtotal - _discountAmount) / _subtotal;
      }
      return sum;
    }
    return (_subtotal - _discountAmount) * docRate / 100;
  }

  double get _total =>
      _subtotal -
      _discountAmount +
      _taxAmount +
      (double.tryParse(_shipping.text) ?? 0);

  Future<void> _pickDate(bool issue) async {
    final initial =
        DateTime.tryParse(
          (issue ? _issueDate : _dueDate).replaceAll('/', '-'),
        ) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (issue) {
          _issueDate = dateKey(picked);
        } else {
          _dueDate = dateKey(picked);
        }
      });
    }
  }

  void _selectClient(Client? client) {
    setState(() {
      _clientId = client?.id;
      _clientName.text = client?.name ?? '';
      _clientCompany.text = client?.company ?? '';
      _clientEmail.text = client?.email ?? '';
      _clientPhone.text = client?.phone ?? '';
      _clientAddress.text = client?.address ?? '';
    });
  }

  Future<void> _showClientPicker(AppState app) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text(context.tr('noClient')),
              onTap: () {
                Navigator.pop(context);
                _selectClient(null);
              },
            ),
            ...app.clients.map(
              (c) => ListTile(
                leading: CircleAvatar(
                  child: Text(
                    c.displayName.isEmpty
                        ? '?'
                        : c.displayName.substring(0, 1).toUpperCase(),
                  ),
                ),
                title: Text(c.displayName),
                subtitle: c.company.isNotEmpty && c.name.isNotEmpty
                    ? Text(c.company)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  _selectClient(c);
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt_rounded),
              title: Text(context.tr('addClient')),
              onTap: () async {
                Navigator.pop(context);
                await context.push('/client/new');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save({bool close = true}) async {
    final ctrl = ref.read(appProvider.notifier);
    final validItems = _items
        .where((i) => i.description.text.trim().isNotEmpty)
        .map((i) => i.toLineItem())
        .toList();
    if (validItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('editorMissingItems'))));
      return;
    }
    if (_number.text.trim().isEmpty && !_numberAllocated) {
      _number.text = ctrl.allocateNumber(_type);
      _numberAllocated = true;
    }
    final doc = InvoiceDocument(
      id: _docId ?? '',
      type: _type,
      number: _number.text.trim(),
      clientId: _clientId,
      clientName: _clientName.text.trim(),
      clientCompany: _clientCompany.text.trim(),
      clientEmail: _clientEmail.text.trim(),
      clientPhone: _clientPhone.text.trim(),
      clientAddress: _clientAddress.text.trim(),
      issueDate: _issueDate,
      dueDate: _dueDate,
      currency: _currency,
      items: validItems,
      discountType: _discountType,
      discountValue: double.tryParse(_discountValue.text) ?? 0,
      taxRate: double.tryParse(_taxRate.text) ?? 0,
      shipping: double.tryParse(_shipping.text) ?? 0,
      amountPaid: _amountPaid,
      notes: _notes.text.trim(),
      terms: _terms.text.trim(),
      paymentLink: _paymentLink.text.trim(),
      signaturePath: _signaturePath,
      status: _status,
      linkedDocId: _linkedDocId,
      createdAt: _createdAt,
    );
    final saved = ctrl.saveDocument(doc);
    _docId = saved.id;
    _createdAt = saved.createdAt;
    if (close && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    _loadOnce(app);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    final titleKey = switch (_type) {
      DocType.invoice => 'editInvoice',
      DocType.estimate => 'editEstimate',
      DocType.receipt => 'editReceipt',
      DocType.proforma => 'editProforma',
      DocType.purchaseOrder => 'editPO',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(titleKey)),
        actions: [
          IconButton(
            tooltip: context.tr('previewPdf'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () async {
              await _save(close: false);
              if (context.mounted && _docId != null) {
                context.push('/doc/$_docId/preview');
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 120),
          children: [
            // ── Type & number row ──
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: context.tr('docNumber'),
                    child: TextField(
                      controller: _number,
                      decoration: InputDecoration(
                        hintText: _type == DocType.invoice
                            ? app.business.invoicePrefix
                            : _type == DocType.estimate
                            ? app.business.estimatePrefix
                            : app.business.receiptPrefix,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LabeledField(
                    label: context.tr('currency'),
                    child: DropdownButtonFormField<String>(
                      initialValue: _currency,
                      isExpanded: true,
                      decoration: const InputDecoration(),
                      items: kCurrencies
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.code,
                              child: Text(
                                '${c.code} · ${c.name(lang)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      selectedItemBuilder: (context) => kCurrencies
                          .map(
                            (c) => Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                c.code,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _currency = v ?? _currency),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: context.tr('issueDate'),
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(formatDate(_issueDate, lang)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LabeledField(
                    label: context.tr('dueDate'),
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.event_rounded, size: 18),
                      label: Text(
                        _dueDate.isEmpty ? '—' : formatDate(_dueDate, lang),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Client ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('billTo'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showClientPicker(app),
                  icon: const Icon(Icons.people_outline_rounded, size: 18),
                  label: Text(context.tr('selectClient')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _field(_clientName, context.tr('clientName')),
            const SizedBox(height: 8),
            _field(_clientCompany, context.tr('company')),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _field(
                    _clientEmail,
                    context.tr('email'),
                    keyboard: TextInputType.emailAddress,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _field(
              _clientPhone,
              context.tr('phone'),
              keyboard: TextInputType.phone,
              direction: TextDirection.ltr,
            ),
            const SizedBox(height: 8),
            _field(_clientAddress, context.tr('address')),
            const SizedBox(height: 20),

            // ── Line items ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('lineItems'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (app.catalog.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _showCatalogPicker(app),
                    icon: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(context.tr('addFromCatalog')),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ..._items.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ItemCard(
                  key: ObjectKey(entry.value),
                  item: entry.value,
                  currency: _currency,
                  onChanged: () => setState(() {}),
                  onRemove: _items.length > 1
                      ? () => setState(() {
                          entry.value.dispose();
                          _items.remove(entry.value);
                        })
                      : null,
                  onPickImage: () => _pickItemImage(entry.value),
                  onRemoveImage: entry.value.imagePath != null
                      ? () => setState(() => entry.value.imagePath = null)
                      : null,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _items.add(_EditableItem())),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('addItem')),
            ),
            const SizedBox(height: 20),

            // ── Totals settings ──
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: context.tr('discount'),
                    child: DropdownButtonFormField<DiscountType>(
                      initialValue: _discountType,
                      decoration: const InputDecoration(),
                      items: [
                        DropdownMenuItem(
                          value: DiscountType.none,
                          child: Text(context.tr('discountNone')),
                        ),
                        DropdownMenuItem(
                          value: DiscountType.percent,
                          child: Text(context.tr('discountPercent')),
                        ),
                        DropdownMenuItem(
                          value: DiscountType.amount,
                          child: Text(context.tr('discountAmount')),
                        ),
                      ],
                      onChanged: (v) => setState(
                        () => _discountType = v ?? DiscountType.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (_discountType != DiscountType.none)
                  Expanded(
                    child: _LabeledField(
                      label: _discountType == DiscountType.percent
                          ? '%'
                          : _currency,
                      child: TextField(
                        controller: _discountValue,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: context.tr('taxRate'),
                    child: TextField(
                      controller: _taxRate,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(hintText: '0'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LabeledField(
                    label: context.tr('shipping'),
                    child: TextField(
                      controller: _shipping,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(hintText: '0'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _TotalsPreview(
              subtotal: _subtotal,
              discount: _discountAmount,
              taxAmount: _taxAmount,
              taxLabel: _items.any((i) => i.tax.text.trim().isNotEmpty)
                  ? context.tr('tax')
                  : '${context.tr('tax')} (${double.tryParse(_taxRate.text) ?? 0}%)',
              shipping: double.tryParse(_shipping.text) ?? 0,
              total: _total,
              currency: _currency,
            ),
            const SizedBox(height: 20),

            // ── Notes & terms ──
            _LabeledField(
              label: context.tr('notes'),
              child: TextField(
                controller: _notes,
                maxLines: 2,
                decoration: InputDecoration(hintText: context.tr('notesHint')),
              ),
            ),
            const SizedBox(height: 8),
            _LabeledField(
              label: context.tr('paymentLink'),
              child: TextField(
                controller: _paymentLink,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  hintText: context.tr('paymentLinkHint'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _LabeledField(
              label: context.tr('signature'),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final path = await SignaturePadPage.show(context);
                  if (path != null) setState(() => _signaturePath = path);
                },
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_signaturePath.isNotEmpty &&
                          File(_signaturePath).existsSync())
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Image.file(
                              File(_signaturePath),
                              height: 48,
                              fit: BoxFit.contain,
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: Text(
                            context.tr('signHereHint'),
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (_signaturePath.isNotEmpty)
                        IconButton(
                          tooltip: context.tr('removeLogo'),
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => setState(() => _signaturePath = ''),
                        )
                      else
                        const Icon(Icons.draw_rounded),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _LabeledField(
              label: context.tr('terms'),
              child: TextField(
                controller: _terms,
                maxLines: 2,
                decoration: InputDecoration(hintText: context.tr('termsHint')),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(context.tr('save')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickItemImage(_EditableItem item) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
    );
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final ext = picked.path.split('.').last;
    final saved = await File(picked.path)
        .copy('${dir.path}/item_${DateTime.now().millisecondsSinceEpoch}.$ext');
    setState(() => item.imagePath = saved.path);
  }

  Future<void> _showCatalogPicker(AppState app) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: app.catalog
              .map(
                (item) => ListTile(
                  title: Text(item.name),
                  subtitle: item.description.isNotEmpty
                      ? Text(item.description)
                      : null,
                  trailing: Text(
                    formatMoney(
                      item.unitPrice,
                      _currency,
                      Localizations.localeOf(context).languageCode,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      // Reuse the first empty row if there is one.
                      final empty = _items
                          .where(
                            (i) =>
                                i.description.text.trim().isEmpty &&
                                i.price.text.trim().isEmpty,
                          )
                          .firstOrNullOrEmpty;
                      final target = empty ?? _EditableItem();
                      target.description.text = item.description.isNotEmpty
                          ? '${item.name} — ${item.description}'
                          : item.name;
                      target.price.text = formatMoneyField(
                          item.unitPrice,
                          Localizations.localeOf(context).languageCode);
                      target.unit.text = item.unit;
                      if (empty == null) _items.add(target);
                    });
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    TextDirection? direction,
  }) => TextField(
    controller: controller,
    keyboardType: keyboard,
    // A phone number keeps its own left-to-right order inside an Arabic
    // paragraph; without this the leading + lands at the wrong end.
    textDirection: direction,
    textAlign:
        direction == TextDirection.ltr ? TextAlign.start : TextAlign.start,
    decoration: InputDecoration(hintText: hint),
  );
}

class _EditableItem {
  _EditableItem();

  factory _EditableItem.from(LineItem item, String lang) {
    final e = _EditableItem();
    e.description.text = item.description;
    e.qty.text = _quantityText(item.quantity);
    e.price.text = formatMoneyField(item.unitPrice, lang);
    e.unit.text = item.unit;
    e.tax.text = item.taxRate?.toString() ?? '';
    e.imagePath = item.imagePath;
    return e;
  }

  final description = TextEditingController();
  final qty = TextEditingController(text: '1');
  final price = TextEditingController();
  final unit = TextEditingController();
  final tax = TextEditingController();
  String? imagePath;

  double get total =>
      (double.tryParse(qty.text) ?? 0) * (_amount(price.text) ?? 0);

  /// A price may be typed with the locale's decimal comma.
  static double? _amount(String text) =>
      double.tryParse(text.replaceAll(',', '.'));

  LineItem toLineItem() => LineItem(
    description: description.text.trim(),
    quantity: double.tryParse(qty.text) ?? 1,
    unitPrice: _amount(price.text) ?? 0,
    unit: unit.text.trim(),
    taxRate: tax.text.trim().isEmpty ? null : double.tryParse(tax.text),
    imagePath: imagePath,
  );

  void dispose() {
    description.dispose();
    qty.dispose();
    price.dispose();
    unit.dispose();
    tax.dispose();
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.currency,
    required this.onChanged,
    this.onRemove,
    this.onPickImage,
    this.onRemoveImage,
  });

  final _EditableItem item;
  final String currency;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onPickImage;
  final VoidCallback? onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: item.description,
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: context.tr('itemDescription'),
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 56,
                  child: TextField(
                    controller: item.qty,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: context.tr('quantity'),
                      contentPadding:
                          const EdgeInsetsDirectional.fromSTEB(8, 14, 8, 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: item.unit,
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: context.tr('unitHint'),
                      contentPadding:
                          const EdgeInsetsDirectional.fromSTEB(8, 14, 8, 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: TextField(
                    controller: item.price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: context.tr('unitPrice'),
                      contentPadding:
                          const EdgeInsetsDirectional.fromSTEB(8, 14, 8, 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                formatMoney(item.total, currency, lang),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 124,
                  child: TextField(
                    controller: item.tax,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      hintText: context.tr('taxPct'),
                      isDense: true,
                      contentPadding:
                          const EdgeInsetsDirectional.fromSTEB(8, 14, 8, 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('lineTaxHint'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (onPickImage != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  if (item.imagePath != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(item.imagePath!),
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.broken_image_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('itemPhotoRemove'),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: theme.colorScheme.error,
                      ),
                      onPressed: onRemoveImage,
                    ),
                  ] else
                    TextButton.icon(
                      onPressed: onPickImage,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(context.tr('itemPhoto')),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TotalsPreview extends StatelessWidget {
  const _TotalsPreview({
    required this.subtotal,
    required this.discount,
    required this.taxAmount,
    required this.taxLabel,
    required this.shipping,
    required this.total,
    required this.currency,
  });

  final double subtotal;
  final double discount;
  final double taxAmount;
  final String taxLabel;
  final double shipping;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    Widget row(String label, double value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : theme.textTheme.bodyMedium,
          ),
          Text(
            formatMoney(value, currency, lang),
            style: bold
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );

    return Card(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            row(context.tr('subtotal'), subtotal),
            if (discount > 0) row(context.tr('discount'), -discount),
            if (taxAmount > 0) row(taxLabel, taxAmount),
            if (shipping > 0) row(context.tr('shipping'), shipping),
            const Divider(height: 16),
            row(context.tr('total'), total, bold: true),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        child,
      ],
    );
  }
}

/// A quantity is a count: no trailing ".0" in the field.
String _quantityText(double q) =>
    q == q.roundToDouble() ? q.toInt().toString() : q.toString();
