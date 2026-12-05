import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';

class ItemsPage extends ConsumerWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('itemsTitle'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/item/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('addCatalogItem')),
      ),
      body: SafeArea(
        child: app.catalog.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 56,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('noItemsYet'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('noItemsBody'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 96),
                itemCount: app.catalog.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final item = app.catalog[i];
                  return Card(
                    child: ListTile(
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: item.description.isNotEmpty
                          ? Text(item.description)
                          : null,
                      trailing: Text(
                        formatMoney(
                          item.unitPrice,
                          app.business.defaultCurrency,
                          lang,
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () => context.push('/item/${item.id}'),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
