import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import '../../core/utils/ext.dart';
import '../documents/document_widgets.dart';

class ClientEditorPage extends ConsumerStatefulWidget {
  const ClientEditorPage({super.key, this.clientId});

  final String? clientId;

  @override
  ConsumerState<ClientEditorPage> createState() => _ClientEditorPageState();
}

class _ClientEditorPageState extends ConsumerState<ClientEditorPage> {
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_name, _company, _email, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty && _company.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('clientRequired'))));
      return;
    }
    final ctrl = ref.read(appProvider.notifier);
    ctrl.saveClient(
      Client(
        id: widget.clientId ?? '',
        name: _name.text.trim(),
        company: _company.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
        notes: _notes.text.trim(),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    final existing = widget.clientId == null
        ? null
        : app.clients.where((c) => c.id == widget.clientId).firstOrNullOrEmpty;

    if (!_loaded && existing != null) {
      _loaded = true;
      _name.text = existing.name;
      _company.text = existing.company;
      _email.text = existing.email;
      _phone.text = existing.phone;
      _address.text = existing.address;
      _notes.text = existing.notes;
    }

    final docs = existing == null
        ? const <InvoiceDocument>[]
        : documentsForClient(app, existing.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(existing == null ? 'addClient' : 'editClient')),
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
                    title: Text(context.tr('deleteClientTitle')),
                    content: Text(context.tr('deleteClientBody')),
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
                  ref.read(appProvider.notifier).deleteClient(existing.id);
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
              decoration: InputDecoration(
                labelText: context.tr('clientName'),
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _company,
              decoration: InputDecoration(
                labelText: context.tr('company'),
                prefixIcon: const Icon(Icons.business_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: context.tr('email'),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: context.tr('phone'),
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _address,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('address'),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(context.tr('save')),
            ),
            if (docs.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                context.tr('tabDocuments'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...docs
                  .take(10)
                  .map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DocumentTile(doc: d),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
