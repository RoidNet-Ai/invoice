import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import '../../core/utils/ext.dart';

class ItemEditorPage extends ConsumerStatefulWidget {
  const ItemEditorPage({super.key, this.itemId});

  final String? itemId;

  @override
  ConsumerState<ItemEditorPage> createState() => _ItemEditorPageState();
}

class _ItemEditorPageState extends ConsumerState<ItemEditorPage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _unit = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_name, _description, _price, _unit]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('itemRequired'))));
      return;
    }
    ref
        .read(appProvider.notifier)
        .saveCatalogItem(
          CatalogItem(
            id: widget.itemId ?? '',
            name: _name.text.trim(),
            description: _description.text.trim(),
            unitPrice: double.tryParse(_price.text) ?? 0,
            unit: _unit.text.trim(),
          ),
        );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final existing = widget.itemId == null
        ? null
        : app.catalog.where((i) => i.id == widget.itemId).firstOrNullOrEmpty;

    if (!_loaded && existing != null) {
      _loaded = true;
      _name.text = existing.name;
      _description.text = existing.description;
      _price.text = existing.unitPrice.toString();
      _unit.text = existing.unit;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(existing == null ? 'addCatalogItem' : 'editCatalogItem'),
        ),
        actions: [
          if (existing != null)
            TextButton.icon(
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: theme.colorScheme.error,
              ),
              label: Text(
                context.tr('delete'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(context.tr('deleteItemTitle')),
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
                if (confirm == true && context.mounted) {
                  ref.read(appProvider.notifier).deleteCatalogItem(existing.id);
                  context.pop();
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: context.tr('itemName')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              decoration: InputDecoration(
                labelText: context.tr('itemDescription'),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.tr('unitPrice'),
                      suffixText: app.business.defaultCurrency,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _unit,
                    decoration: InputDecoration(
                      labelText: context.tr('unit'),
                      hintText: context.tr('unitHint'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
