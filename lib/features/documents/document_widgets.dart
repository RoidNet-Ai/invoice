import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';

String statusLabel(BuildContext context, InvoiceDocument doc) {
  if (doc.isOverdue) return context.tr('statusOverdue');
  return switch (doc.status) {
    DocStatus.draft => context.tr('statusDraft'),
    DocStatus.sent => context.tr('statusSent'),
    DocStatus.partiallyPaid => context.tr('statusPartiallyPaid'),
    DocStatus.paid => context.tr('statusPaid'),
    DocStatus.accepted => context.tr('statusAccepted'),
    DocStatus.declined => context.tr('statusDeclined'),
    DocStatus.issued => context.tr('statusIssued'),
    DocStatus.cancelled => context.tr('statusCancelled'),
  };
}

/// Paid/success green tuned per brightness so chip text always passes
/// WCAG AA (4.5:1) against its tinted background.
Color paidColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? const Color(0xFF1B5E20)
    : const Color(0xFF81C784);

Color statusColor(BuildContext context, InvoiceDocument doc) {
  final scheme = Theme.of(context).colorScheme;
  if (doc.isOverdue) return scheme.error;
  return switch (doc.status) {
    // outline (4.06:1) fails AA for text; onSurfaceVariant is 8.4:1.
    DocStatus.draft => scheme.onSurfaceVariant,
    DocStatus.sent => scheme.primary,
    DocStatus.partiallyPaid => scheme.tertiary,
    DocStatus.paid => paidColor(context),
    DocStatus.accepted => paidColor(context),
    DocStatus.declined => scheme.error,
    DocStatus.issued => paidColor(context),
    DocStatus.cancelled => scheme.onSurfaceVariant,
  };
}

String docTypeLabel(BuildContext context, DocType type) => switch (type) {
  DocType.invoice => context.tr('typeInvoice'),
  DocType.estimate => context.tr('typeEstimate'),
  DocType.receipt => context.tr('typeReceipt'),
  DocType.proforma => context.tr('typeProforma'),
  DocType.purchaseOrder => context.tr('typePO'),
};

IconData docTypeIcon(DocType type) => switch (type) {
  DocType.invoice => Icons.receipt_long_rounded,
  DocType.estimate => Icons.request_quote_rounded,
  DocType.receipt => Icons.payments_rounded,
  DocType.proforma => Icons.article_outlined,
  DocType.purchaseOrder => Icons.shopping_cart_outlined,
};

class DocumentTile extends StatelessWidget {
  const DocumentTile({super.key, required this.doc});

  final InvoiceDocument doc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final status = statusLabel(context, doc);
    final color = statusColor(context, doc);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/doc/${doc.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(docTypeIcon(doc.type), color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.clientName.isNotEmpty
                          ? doc.clientName
                          : (doc.clientCompany.isNotEmpty
                                ? doc.clientCompany
                                : doc.number),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            docTypeLabel(context, doc.type),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // The document number keeps priority: it never
                        // shrinks; the date takes what space is left and
                        // wraps to a second line instead of cutting text.
                        Text(
                          ' ${doc.number}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                        ),
                        Flexible(
                          child: Text(
                            ' · ${formatDate(doc.issueDate, lang)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(doc.total, doc.currency, lang),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
