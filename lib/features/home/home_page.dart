import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../documents/document_widgets.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final currency = app.business.defaultCurrency;
    final needsSetup = app.business.name.trim().isEmpty;

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? context.tr('goodMorning')
        : context.tr(hour < 18 ? 'goodAfternoon' : 'goodEvening');

    return Scaffold(
      bottomNavigationBar: const BannerAdBar(),
      appBar: AppBar(
        title: Text(context.tr('dashboardTitle')),
        actions: [
          IconButton(
            tooltip: context.tr('reports'),
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => context.push('/reports'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            Text(
              app.business.name.isEmpty
                  ? greeting
                  : lang == 'ar'
                  ? '$greeting، ${app.business.name}'
                  : '$greeting, ${app.business.name}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (needsSetup)
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('setupBusinessTitle'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('setupBusinessBody'),
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.push('/settings/business'),
                        child: Text(context.tr('setupBusinessAction')),
                      ),
                    ],
                  ),
                ),
              ),
            if (needsSetup) const SizedBox(height: 16),
            _NewInvoiceHero(app: app, currency: currency, lang: lang),
            const SizedBox(height: 12),
            _StatusTiles(app: app),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: context.tr('outstanding'),
                    value: formatMoneyCompact(
                      outstandingTotal(app),
                      currency,
                      lang,
                    ),
                    icon: Icons.schedule_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: context.tr('overdue'),
                    value: formatMoneyCompact(
                      overdueTotal(app),
                      currency,
                      lang,
                    ),
                    icon: Icons.warning_amber_rounded,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: context.tr('paidThisMonth'),
                    value: formatMoneyCompact(
                      paidThisMonth(app),
                      currency,
                      lang,
                    ),
                    icon: Icons.payments_outlined,
                    color: paidColor(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: context.tr('drafts'),
                    value: '${draftCount(app)}',
                    icon: Icons.edit_note_rounded,
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              context.tr('quickActions'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.receipt_long_rounded,
                    label: context.tr('newInvoice'),
                    onTap: () => context.push('/doc/new/invoice'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.request_quote_rounded,
                    label: context.tr('newEstimate'),
                    onTap: () => context.push('/doc/new/estimate'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.payments_rounded,
                    label: context.tr('newReceipt'),
                    onTap: () => context.push('/doc/new/receipt'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.article_outlined,
                    label: context.tr('newProforma'),
                    onTap: () => context.push('/doc/new/proforma'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.shopping_cart_outlined,
                    label: context.tr('newPO'),
                    onTap: () => context.push('/doc/new/purchaseOrder'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.person_add_alt_rounded,
                    label: context.tr('newClient'),
                    onTap: () => context.push('/client/new'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('recentDocuments'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (app.documents.isNotEmpty)
                  TextButton(
                    onPressed: () => context.go('/documents'),
                    child: Text(context.tr('viewAll')),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (app.documents.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('noDocumentsYet'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('createFirstDocument'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ...app.documents
                  .take(5)
                  .map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DocumentTile(doc: d),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big "New invoice" button over a live preview of the latest document.
class _NewInvoiceHero extends ConsumerWidget {
  const _NewInvoiceHero({
    required this.app,
    required this.currency,
    required this.lang,
  });
  final AppState app;
  final String currency;
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final latest = app.documents.isEmpty ? null : app.documents.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            textStyle: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          onPressed: () => context.push('/doc/new/invoice'),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('newInvoice')),
        ),
        if (latest != null) ...[
          const SizedBox(height: 12),
          _LivePreview(doc: latest, currency: currency, lang: lang),
        ],
      ],
    );
  }
}

/// Paper-style mini preview of the latest document, with a rotated PAID
/// stamp when it is settled.
class _LivePreview extends StatelessWidget {
  const _LivePreview({
    required this.doc,
    required this.currency,
    required this.lang,
  });
  final InvoiceDocument doc;
  final String currency;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = doc.status == DocStatus.paid;
    const figures = [FontFeature.tabularFigures()];
    return Stack(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        doc.number.isEmpty ? '—' : doc.number,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: figures,
                        ),
                      ),
                    ),
                    Text(
                      statusLabel(context, doc),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  doc.clientName.isEmpty
                      ? context.tr('noDocumentsYet')
                      : doc.clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  formatMoneyCompact(doc.total, currency, lang),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: figures,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (paid)
          PositionedDirectional(
            end: 14,
            top: 40,
            child: Transform.rotate(
              angle: -0.21,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: paidColor(context), width: 2.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  context.tr('paidStamp'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: paidColor(context),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Status tiles: how many documents sit in each state.
class _StatusTiles extends StatelessWidget {
  const _StatusTiles({required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var draft = 0, sent = 0, overdue = 0, paid = 0;
    for (final d in app.documents) {
      if (d.isOverdue) {
        overdue++;
      } else {
        switch (d.status) {
          case DocStatus.draft:
            draft++;
          case DocStatus.sent:
          case DocStatus.partiallyPaid:
            sent++;
          case DocStatus.paid:
          case DocStatus.accepted:
            paid++;
          default:
            break;
        }
      }
    }
    Widget tile(String label, int n, Color color) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Text(
                '$n',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        tile(context.tr('statusDraft'), draft, AppColors.inkSoft),
        const SizedBox(width: 8),
        tile(context.tr('statusSent'), sent, theme.colorScheme.primary),
        const SizedBox(width: 8),
        tile(context.tr('statusOverdue'), overdue, theme.colorScheme.error),
        const SizedBox(width: 8),
        tile(context.tr('statusPaid'), paid, paidColor(context)),
      ],
    );
  }
}
