import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/native_ad_bar.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import 'document_widgets.dart';

class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key});

  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  DocType? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);

    final docs = app.documents.where((d) {
      if (_filter != null && d.type != _filter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final hay = '${d.number} ${d.clientName} ${d.clientCompany}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList()..sort((a, b) => b.issueDate.compareTo(a.issueDate));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('documentsTitle'))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
              child: TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: context.tr('searchDocuments'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                children: [
                  _chip(null, context.tr('filterAll')),
                  const SizedBox(width: 8),
                  _chip(DocType.invoice, context.tr('filterInvoices')),
                  const SizedBox(width: 8),
                  _chip(DocType.estimate, context.tr('filterEstimates')),
                  const SizedBox(width: 8),
                  _chip(DocType.receipt, context.tr('filterReceipts')),
                  _chip(DocType.proforma, context.tr('filterProforma')),
                  _chip(DocType.purchaseOrder, context.tr('filterPO')),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: docs.isEmpty
                  ? Center(
                      child: Text(
                        context.tr(
                          app.documents.isEmpty
                              ? 'noDocumentsYet'
                              : 'noResults',
                        ),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        0,
                        16,
                        16,
                      ),
                      // Native ad sits in the list after the 3rd document
                      // (labelled "Ad" by the platform factory); it
                      // collapses to nothing for Pro / no-fill.
                      itemCount: docs.length + (docs.length >= 3 ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        if (docs.length >= 3 && i == 3) {
                          return const NativeAdBar();
                        }
                        return DocumentTile(
                          doc: docs[i > 3 && docs.length >= 3 ? i - 1 : i],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(DocType? type, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == type,
      onSelected: (_) => setState(() => _filter = type),
    );
  }
}
