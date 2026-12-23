import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/strings.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';
import 'report_data.dart';

/// Income reports + CSV export. Answers "how much did I bill and collect?"
/// without leaving the device, and feeds accounting/tax prep.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  ReportPeriod _period = ReportPeriod.thisMonth;

  Future<void> _exportCsv(BuildContext context, List<dynamic> docs) async {
    final csv = buildCsv(docs.cast());
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/invoice_report_${_period.name}.csv');
    await file.writeAsString(csv);
    if (!context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final range = periodRange(_period, DateTime.now());
    final docs = docsInRange(app.documents, range);
    final totals = aggregateByCurrency(docs);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('reports')),
        actions: [
          IconButton(
            tooltip: context.tr('exportCsv'),
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: docs.isEmpty ? null : () => _exportCsv(context, docs),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<ReportPeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ReportPeriod.thisMonth,
                label: Text(context.tr('periodThisMonth')),
              ),
              ButtonSegment(
                value: ReportPeriod.lastMonth,
                label: Text(context.tr('periodLastMonth')),
              ),
              ButtonSegment(
                value: ReportPeriod.thisYear,
                label: Text(context.tr('periodThisYear')),
              ),
              ButtonSegment(
                value: ReportPeriod.allTime,
                label: Text(context.tr('periodAllTime')),
              ),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 16),
          if (totals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  context.tr('reportEmpty'),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (final t in totals.values) ...[
              _CurrencyCard(totals: t, lang: lang),
              const SizedBox(height: 12),
            ],
          if (totals.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              context.tr('perClient'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final currency in totals.keys)
              ..._clientTiles(context, docs, currency, lang),
          ],
        ],
      ),
    );
  }

  List<Widget> _clientTiles(
    BuildContext context,
    List<dynamic> docs,
    String currency,
    String lang,
  ) {
    final theme = Theme.of(context);
    final clients = perClient(docs.cast(), currency);
    return [
      for (final c in clients)
        Card(
          child: ListTile(
            title: Text(
              c.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              context.tr(
                Localizations.localeOf(context).languageCode == 'ar'
                    ? (c.count == 1
                          ? 'reportInvoiceCountOne'
                          : c.count == 2
                          ? 'reportInvoiceCountTwo'
                          : 'reportInvoiceCount')
                    : (c.count == 1
                          ? 'reportInvoiceCountOne'
                          : 'reportInvoiceCount'),
                {'count': '${c.count}'},
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatMoneyCompact(c.invoiced, currency, lang),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  context.tr('reportCollectedAmount', {
                    'total': formatMoneyCompact(c.collected, currency, lang),
                  }),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

class _CurrencyCard extends StatelessWidget {
  const _CurrencyCard({required this.totals, required this.lang});

  final CurrencyTotals totals;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The figure shrinks rather than clips, and the label wraps rather than
    // clipping: at 390dp a long German or Turkish label beside a long currency
    // amount is the normal case, not the edge one.
    Widget stat(String label, String value, {Color? color, bool expanded = true}) {
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
              maxLines: 1,
              softWrap: false,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
      return expanded ? Expanded(child: column) : column;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // No bare currency heading: every figure below already reads
            // "SAR 19,492.50", so a heading saying "SAR" says it a fifth time.
            // Two figures side by side only when there is room for two. Below
            // that they stack, because side by side is what made them touch.
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 360;
                final first = stat(
                  context.tr('reportInvoiced'),
                  formatMoneyCompact(totals.invoiced, totals.currency, lang),
                  expanded: wide,
                );
                final second = stat(
                  context.tr('reportCollected'),
                  formatMoneyCompact(totals.collected, totals.currency, lang),
                  expanded: wide,
                );
                final third = stat(
                  context.tr('reportOutstanding'),
                  formatMoneyCompact(totals.outstanding, totals.currency, lang),
                  expanded: wide,
                );
                final fourth = stat(
                  context.tr('reportOverdueCount', {
                    'count': '${totals.overdueCount}',
                  }),
                  formatMoneyCompact(
                    totals.overdueAmount,
                    totals.currency,
                    lang,
                  ),
                  color: totals.overdueCount > 0
                      ? theme.colorScheme.error
                      : null,
                  expanded: wide,
                );
                if (wide) {
                  return Column(
                    children: [
                      Row(children: [first, second]),
                      const SizedBox(height: 12),
                      Row(children: [third, fourth]),
                      if (totals.draftCount > 0) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            context.tr('reportDraftsNotIncluded', {
                              'count': '${totals.draftCount}',
                            }),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    first,
                    const SizedBox(height: 10),
                    second,
                    const SizedBox(height: 10),
                    third,
                    const SizedBox(height: 10),
                    fourth,
                    if (totals.draftCount > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        context.tr('reportDraftsNotIncluded', {
                          'count': '${totals.draftCount}',
                        }),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
