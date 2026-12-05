import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';

/// Lists recurring invoice rules: pause/resume or delete them.
/// Rules are created from an invoice's "Repeat…" action.
class RecurringPage extends ConsumerWidget {
  const RecurringPage({super.key});

  String _freqLabel(BuildContext context, RecurringFrequency f) => switch (f) {
    RecurringFrequency.weekly => context.tr('repeatWeekly'),
    RecurringFrequency.monthly => context.tr('repeatMonthly'),
    RecurringFrequency.yearly => context.tr('repeatYearly'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('recurringTitle'))),
      body: app.recurringRules.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  context.tr('recurringEmpty'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final rule in app.recurringRules)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.14,
                        ),
                        child: Icon(
                          Icons.autorenew_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        rule.template.clientName.isNotEmpty
                            ? rule.template.clientName
                            : rule.template.clientCompany,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        context.tr('recurringSub', {
                          'freq': _freqLabel(context, rule.frequency),
                          'date': formatDate(rule.nextRun, lang),
                          'total': formatMoneyCompact(
                            rule.template.total,
                            rule.template.currency,
                            lang,
                          ),
                        }),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: rule.active,
                            onChanged: (v) => ctrl.saveRecurringRule(
                              rule.copyWith(active: v),
                            ),
                          ),
                          IconButton(
                            tooltip: context.tr('delete'),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: theme.colorScheme.error,
                            ),
                            onPressed: () => ctrl.deleteRecurringRule(rule.id),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
