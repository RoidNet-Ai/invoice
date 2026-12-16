import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/l10n/strings.dart';
import '../../core/premium/pro_controller.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';
import '../documents/document_widgets.dart';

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
            if (!ref.watch(proProvider).isPro) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('rewardedBonusTitle'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('rewardedBonusBody'),
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final earned =
                              await FullScreenAds.instance.showRewarded();
                          if (!context.mounted) return;
                          if (earned) {
                            await grantRewardedBonus();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr('rewardedBonusDone'),
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr('rewardedUnavailable'),
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.play_circle_outline_rounded),
                        label: Text(context.tr('rewardedBonusCta')),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
