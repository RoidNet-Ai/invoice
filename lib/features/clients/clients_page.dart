import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';
import '../../core/store/app_store.dart';
import 'contacts_import.dart';

class ClientsPage extends ConsumerWidget {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('clientsTitle')),
        actions: [
          IconButton(
            tooltip: context.tr('importContacts'),
            icon: const Icon(Icons.import_contacts_rounded),
            onPressed: () => showContactsImport(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/client/new'),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: Text(context.tr('addClient')),
      ),
      body: SafeArea(
        child: app.clients.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.people_outline_rounded,
                        size: 56,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('noClientsYet'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('noClientsBody'),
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
                itemCount: app.clients.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final c = app.clients[i];
                  final docs = documentsForClient(app, c.id);
                  final total = docs
                      .where((d) => d.type == DocType.invoice)
                      .fold(0.0, (s, d) => s + d.total);
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        8,
                        8,
                        8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          c.displayName.isEmpty
                              ? '?'
                              : c.displayName.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        c.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (c.company.isNotEmpty && c.name.isNotEmpty)
                            Text(c.company),
                          if (c.phone.isNotEmpty) Text('\u2066${c.phone}\u2069'),
                          if (docs.isNotEmpty)
                            Text(
                              context.tr(
                                lang == 'ar'
                                    ? (docs.length == 1
                                          ? 'clientInvoicesOne'
                                          : docs.length == 2
                                          ? 'clientInvoicesTwo'
                                          : 'clientInvoices')
                                    : (docs.length == 1
                                          ? 'clientInvoicesOne'
                                          : 'clientInvoices'),
                                {
                                  'count': '${docs.length}',
                                  'total': formatMoneyCompact(
                                    total,
                                    app.business.defaultCurrency,
                                    lang,
                                  ),
                                },
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/client/${c.id}'),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
