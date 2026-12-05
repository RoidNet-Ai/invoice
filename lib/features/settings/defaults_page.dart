import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';

class DefaultsPage extends ConsumerStatefulWidget {
  const DefaultsPage({super.key});

  @override
  ConsumerState<DefaultsPage> createState() => _DefaultsPageState();
}

class _DefaultsPageState extends ConsumerState<DefaultsPage> {
  final _taxRate = TextEditingController();
  final _dueDays = TextEditingController();
  final _notes = TextEditingController();
  final _paymentLink = TextEditingController();
  final _terms = TextEditingController();
  final _invPrefix = TextEditingController();
  final _estPrefix = TextEditingController();
  final _rctPrefix = TextEditingController();
  final _invNext = TextEditingController();
  final _estNext = TextEditingController();
  final _rctNext = TextEditingController();
  final _proPrefix = TextEditingController();
  final _poPrefix = TextEditingController();
  final _proNext = TextEditingController();
  final _poNext = TextEditingController();
  String _currency = 'USD';
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [
      _taxRate,
      _dueDays,
      _notes,
      _paymentLink,
      _terms,
      _invPrefix,
      _estPrefix,
      _rctPrefix,
      _invNext,
      _estNext,
      _rctNext,
      _proPrefix,
      _poPrefix,
      _proNext,
      _poNext,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final b = ref.read(appProvider).business;
    ref
        .read(appProvider.notifier)
        .saveBusiness(
          b.copyWith(
            defaultCurrency: _currency,
            defaultTaxRate: double.tryParse(_taxRate.text) ?? 0,
            defaultDueDays: int.tryParse(_dueDays.text) ?? 14,
            defaultNotes: _notes.text.trim(),
            defaultPaymentLink: _paymentLink.text.trim(),
            defaultTerms: _terms.text.trim(),
            invoicePrefix: _invPrefix.text.trim(),
            estimatePrefix: _estPrefix.text.trim(),
            receiptPrefix: _rctPrefix.text.trim(),
            nextInvoiceNumber: int.tryParse(_invNext.text) ?? 1,
            nextEstimateNumber: int.tryParse(_estNext.text) ?? 1,
            nextReceiptNumber: int.tryParse(_rctNext.text) ?? 1,
            proformaPrefix: _proPrefix.text.trim(),
            poPrefix: _poPrefix.text.trim(),
            nextProformaNumber: int.tryParse(_proNext.text) ?? 1,
            nextPoNumber: int.tryParse(_poNext.text) ?? 1,
          ),
        );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('defaultsSaved'))));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    if (!_loaded) {
      _loaded = true;
      final b = app.business;
      _currency = b.defaultCurrency;
      _taxRate.text = b.defaultTaxRate == 0 ? '' : '${b.defaultTaxRate}';
      _dueDays.text = '${b.defaultDueDays}';
      _notes.text = b.defaultNotes;
      _paymentLink.text = b.defaultPaymentLink;
      _terms.text = b.defaultTerms;
      _invPrefix.text = b.invoicePrefix;
      _estPrefix.text = b.estimatePrefix;
      _rctPrefix.text = b.receiptPrefix;
      _invNext.text = '${b.nextInvoiceNumber}';
      _estNext.text = '${b.nextEstimateNumber}';
      _rctNext.text = '${b.nextReceiptNumber}';
      _proPrefix.text = b.proformaPrefix;
      _poPrefix.text = b.poPrefix;
      _proNext.text = '${b.nextProformaNumber}';
      _poNext.text = '${b.nextPoNumber}';
    }

    Widget section(String t) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 4),
      child: Text(
        t,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('documentDefaults'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            section(context.tr('documentDefaults')),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.tr('defaultCurrency'),
              ),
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
              onChanged: (v) => setState(() => _currency = v ?? _currency),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taxRate,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.tr('defaultTaxRate'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _dueDays,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('defaultDueDays'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _paymentLink,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: context.tr('paymentLink'),
                hintText: context.tr('paymentLinkHint'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('defaultNotes'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _terms,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('defaultTerms'),
              ),
            ),
            section(context.tr('numbering')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _invPrefix,
                    decoration: InputDecoration(
                      labelText: context.tr('invoicePrefix'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _invNext,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('nextNumber'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _estPrefix,
                    decoration: InputDecoration(
                      labelText: context.tr('estimatePrefix'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _estNext,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('nextNumber'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _rctPrefix,
                    decoration: InputDecoration(
                      labelText: context.tr('receiptPrefix'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _rctNext,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('nextNumber'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proPrefix,
                    decoration: InputDecoration(
                      labelText: context.tr('proformaPrefix'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _proNext,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('nextNumber'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _poPrefix,
                    decoration: InputDecoration(
                      labelText: context.tr('poPrefix'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _poNext,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('nextNumber'),
                    ),
                  ),
                ),
              ],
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
}
