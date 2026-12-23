import '../../core/ads/fullscreen_ads.dart';
import '../../core/premium/pro_controller.dart';
import '../../core/review_prompt.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';
import '../premium/paywall_gate.dart';
import '../../core/utils/ext.dart';
import 'document_widgets.dart';

class DocumentDetailPage extends ConsumerWidget {
  const DocumentDetailPage({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final doc = app.documents.where((d) => d.id == docId).firstOrNullOrEmpty;

    if (doc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.tr('error'))),
      );
    }

    final linked = doc.linkedDocId == null
        ? null
        : app.documents
              .where((d) => d.id == doc.linkedDocId)
              .firstOrNullOrEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text('${docTypeLabel(context, doc.type)} ${doc.number}'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/doc/${doc.id}/edit'),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(context.tr('edit')),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'duplicate') {
                final copy = InvoiceDocument(
                  id: '',
                  type: doc.type,
                  number: ctrl.allocateNumber(doc.type),
                  clientId: doc.clientId,
                  clientName: doc.clientName,
                  clientCompany: doc.clientCompany,
                  clientEmail: doc.clientEmail,
                  clientPhone: doc.clientPhone,
                  clientAddress: doc.clientAddress,
                  issueDate: dateKey(DateTime.now()),
                  dueDate: doc.dueDate,
                  currency: doc.currency,
                  items: doc.items,
                  discountType: doc.discountType,
                  discountValue: doc.discountValue,
                  taxRate: doc.taxRate,
                  shipping: doc.shipping,
                  notes: doc.notes,
                  terms: doc.terms,
                  paymentLink: doc.paymentLink,
                );
                final saved = ctrl.saveDocument(copy);
                if (context.mounted) {
                  context.pushReplacement('/doc/${saved.id}');
                }
              } else if (v == 'repeat') {
                final freq = await showModalBottomSheet<RecurringFrequency>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.calendar_view_week_rounded),
                          title: Text(context.tr('repeatWeekly')),
                          onTap: () =>
                              Navigator.pop(context, RecurringFrequency.weekly),
                        ),
                        ListTile(
                          leading: const Icon(Icons.calendar_month_rounded),
                          title: Text(context.tr('repeatMonthly')),
                          onTap: () => Navigator.pop(
                            context,
                            RecurringFrequency.monthly,
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.event_repeat_rounded),
                          title: Text(context.tr('repeatYearly')),
                          onTap: () =>
                              Navigator.pop(context, RecurringFrequency.yearly),
                        ),
                      ],
                    ),
                  ),
                );
                if (freq != null) {
                  final base = doc.issueDate.isNotEmpty
                      ? doc.issueDate
                      : dateKey(DateTime.now());
                  ctrl.saveRecurringRule(
                    RecurringRule(
                      id: '',
                      template: doc.copyWith(type: DocType.invoice),
                      frequency: freq,
                      nextRun: RecurringRule.step(base, freq),
                    ),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.tr('recurringCreated'))),
                    );
                  }
                }
              } else if (v == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(context.tr('deleteConfirmTitle')),
                    content: Text(context.tr('deleteConfirmBody')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(context.tr('cancel')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(context.tr('delete')),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  ctrl.deleteDocument(doc.id);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (context) => [
              if (doc.type == DocType.invoice)
                PopupMenuItem(
                  value: 'repeat',
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.autorenew_rounded),
                    title: Text(context.tr('repeat')),
                  ),
                ),
              PopupMenuItem(
                value: 'duplicate',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.copy_rounded),
                  title: Text(context.tr('duplicate')),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    context.tr('delete'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            // Status + total header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor(
                                context,
                                doc,
                              ).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              statusLabel(context, doc),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: statusColor(context, doc),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            doc.clientName.isNotEmpty
                                ? doc.clientName
                                : doc.clientCompany,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${context.tr('issueDate')}: ${formatDate(doc.issueDate, lang)}'
                            '${doc.dueDate.isNotEmpty ? '  ·  ${context.tr('dueDate')}: ${formatDate(doc.dueDate, lang)}' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatMoney(doc.total, doc.currency, lang),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Totals card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row(
                      context,
                      context.tr('subtotal'),
                      formatMoney(doc.subtotal, doc.currency, lang),
                    ),
                    if (doc.discountAmount > 0)
                      _row(
                        context,
                        context.tr('discount'),
                        '-${formatMoney(doc.discountAmount, doc.currency, lang)}',
                      ),
                    if (doc.taxAmount > 0)
                      _row(
                        context,
                        doc.hasPerLineTax
                            ? context.tr('tax')
                            : '${context.tr('tax')} (${doc.taxRate == doc.taxRate.roundToDouble() ? doc.taxRate.toInt() : doc.taxRate}%)',
                        formatMoney(doc.taxAmount, doc.currency, lang),
                      ),
                    if (doc.shipping > 0)
                      _row(
                        context,
                        context.tr('shipping'),
                        formatMoney(doc.shipping, doc.currency, lang),
                      ),
                    const Divider(height: 20),
                    _row(
                      context,
                      context.tr('total'),
                      formatMoney(doc.total, doc.currency, lang),
                      bold: true,
                    ),
                    if (doc.amountPaid > 0) ...[
                      _row(
                        context,
                        context.tr('amountPaid'),
                        formatMoney(doc.amountPaid, doc.currency, lang),
                      ),
                      _row(
                        context,
                        context.tr('balanceDue'),
                        formatMoney(doc.balanceDue, doc.currency, lang),
                        bold: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Items
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('lineItems'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...doc.items.map(
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                i.description,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              '${i.quantity == i.quantity.roundToDouble() ? i.quantity.toInt() : i.quantity} × ${formatMoney(i.unitPrice, doc.currency, lang)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              formatMoney(i.total, doc.currency, lang),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (linked != null) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.link_rounded),
                  title: Text(context.tr('linkedDocument')),
                  subtitle: Text(
                    '${docTypeLabel(context, linked.type)} ${linked.number}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/doc/${linked.id}'),
                ),
              ),
            ],

            if (doc.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('notes'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(doc.notes, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),

            // ── Actions ──
            FilledButton.icon(
              onPressed: () async {
                await maybeShowPdfPaywall(context, ref);
                if (context.mounted) {
                  await context.push<void>('/doc/${doc.id}/preview');
                  rewardedWatermarkFree = false;
                  FullScreenAds.instance.maybeShowInterstitial();
                  await ReviewPrompt.afterSuccess();
                }
              },
              icon: const Icon(Icons.share_rounded),
              label: Text(context.tr('sharePdf')),
            ),
            const SizedBox(height: 8),
            if (doc.type == DocType.invoice && doc.status == DocStatus.draft)
              OutlinedButton.icon(
                onPressed: () {
                  ctrl.setDocStatus(doc.id, DocStatus.sent);
                },
                icon: const Icon(Icons.send_rounded),
                label: Text(context.tr('markAsSent')),
              ),
            if (doc.type == DocType.invoice &&
                doc.status != DocStatus.paid &&
                doc.status != DocStatus.cancelled &&
                doc.status != DocStatus.draft) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _recordPaymentSheet(context, ref, doc),
                icon: const Icon(Icons.payments_outlined),
                label: Text(context.tr('recordPayment')),
              ),
            ],
            if (doc.type == DocType.invoice &&
                doc.status != DocStatus.paid &&
                doc.status != DocStatus.cancelled &&
                doc.status != DocStatus.draft) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  ctrl.saveDocument(
                    doc.copyWith(amountPaid: doc.total, status: DocStatus.paid),
                  );
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(context.tr('markAsPaid')),
              ),
            ],
            if (doc.type == DocType.invoice &&
                doc.status == DocStatus.paid &&
                !app.documents.any(
                  (d) => d.type == DocType.receipt && d.linkedDocId == doc.id,
                )) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final receipt = ctrl.issueReceipt(doc.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.tr('receiptIssued', {'number': receipt.number}),
                      ),
                    ),
                  );
                  context.push('/doc/${receipt.id}');
                },
                icon: const Icon(Icons.receipt_rounded),
                label: Text(context.tr('issueReceipt')),
              ),
            ],
            if (doc.type == DocType.estimate ||
                doc.type == DocType.proforma) ...[
              if (doc.status == DocStatus.draft) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => ctrl.setDocStatus(doc.id, DocStatus.sent),
                  icon: const Icon(Icons.send_rounded),
                  label: Text(context.tr('markAsSent')),
                ),
              ],
              if (doc.status == DocStatus.sent) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ctrl.setDocStatus(doc.id, DocStatus.declined),
                        icon: const Icon(Icons.close_rounded),
                        label: Text(context.tr('markDeclined')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () =>
                            ctrl.setDocStatus(doc.id, DocStatus.accepted),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(context.tr('markAccepted')),
                      ),
                    ),
                  ],
                ),
              ],
              if (doc.status == DocStatus.sent ||
                  doc.status == DocStatus.accepted) ...[
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () {
                    final invoice = ctrl.convertEstimateToInvoice(doc.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          context.tr('convertedToInvoice', {
                            'number': invoice.number,
                          }),
                        ),
                      ),
                    );
                    context.pushReplacement('/doc/${invoice.id}');
                  },
                  icon: const Icon(Icons.transform_rounded),
                  label: Text(context.tr('convertToInvoice')),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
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
            value,
            style: bold
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Future<void> _recordPaymentSheet(
    BuildContext context,
    WidgetRef ref,
    InvoiceDocument doc,
  ) async {
    final ctrl = ref.read(appProvider.notifier);
    final controller = TextEditingController(
      text: doc.balanceDue.toStringAsFixed(2),
    );
    final lang = Localizations.localeOf(context).languageCode;
    final confirmed = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: 20,
            end: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('recordPayment'),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: context.tr('amount'),
                  suffixText: doc.currency,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () {
                    controller.text = doc.balanceDue.toStringAsFixed(2);
                  },
                  child: Text(
                    '${context.tr('fullAmount')}: ${formatMoney(doc.balanceDue, doc.currency, lang)}',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () {
                  final v = double.tryParse(controller.text);
                  Navigator.pop(context, v);
                },
                child: Text(context.tr('save')),
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != null && confirmed > 0) {
      ctrl.recordPayment(doc.id, confirmed);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr('paymentRecorded'))));
      }
    }
  }
}
