import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';

/// Imports phone contacts as clients. On-device only: contacts are read,
/// shown for selection and copied into the client list; nothing leaves the
/// device.
Future<void> showContactsImport(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final status = await FlutterContacts.permissions.request(PermissionType.read);
  if (!context.mounted) return;
  if (status != PermissionStatus.granted &&
      status != PermissionStatus.limited) {
    messenger.showSnackBar(
      SnackBar(content: Text(context.tr('importContactsDenied'))),
    );
    return;
  }
  final contacts = await FlutterContacts.getAll(
    properties: {
      ContactProperty.name,
      ContactProperty.phone,
      ContactProperty.email,
      ContactProperty.organization,
    },
  );
  if (!context.mounted) return;

  final existing = ref.read(appProvider).clients;
  String digits(String s) => s.replaceAll(RegExp(r'\D'), '');
  final existingPhones = existing.map((c) => digits(c.phone)).toSet()
    ..remove('');
  final existingEmails =
      existing.map((c) => c.email.trim().toLowerCase()).toSet()..remove('');

  final candidates = <_Candidate>[];
  for (final c in contacts) {
    final name = (c.displayName ?? '').trim();
    if (name.isEmpty) continue;
    final phone = c.phones.isNotEmpty ? c.phones.first.number.trim() : '';
    final email = c.emails.isNotEmpty ? c.emails.first.address.trim() : '';
    if (phone.isEmpty && email.isEmpty) continue;
    final isDupe =
        (phone.isNotEmpty && existingPhones.contains(digits(phone))) ||
        (email.isNotEmpty && existingEmails.contains(email.toLowerCase()));
    if (isDupe) continue;
    candidates.add(
      _Candidate(
        name: name,
        company: c.organizations.isNotEmpty
            ? (c.organizations.first.name ?? '').trim()
            : '',
        phone: phone,
        email: email,
      ),
    );
  }

  if (candidates.isEmpty) {
    messenger.showSnackBar(
      SnackBar(content: Text(context.tr('importContactsNone'))),
    );
    return;
  }

  await showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _ImportSheet(candidates: candidates),
  );
}

class _Candidate {
  const _Candidate({
    required this.name,
    required this.company,
    required this.phone,
    required this.email,
  });

  final String name;
  final String company;
  final String phone;
  final String email;
}

class _ImportSheet extends ConsumerStatefulWidget {
  const _ImportSheet({required this.candidates});

  final List<_Candidate> candidates;

  @override
  ConsumerState<_ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends ConsumerState<_ImportSheet> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, scroll) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('importContactsPick'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      if (_selected.length == widget.candidates.length) {
                        _selected.clear();
                      } else {
                        _selected
                          ..clear()
                          ..addAll(
                            List.generate(widget.candidates.length, (i) => i),
                          );
                      }
                    }),
                    child: Text(context.tr('selectAll')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: widget.candidates.length,
                itemBuilder: (context, i) {
                  final c = widget.candidates[i];
                  final subtitle = [
                    if (c.company.isNotEmpty) c.company,
                    if (c.phone.isNotEmpty) '\u2066${c.phone}\u2069',
                    if (c.email.isNotEmpty) '\u2066${c.email}\u2069',
                  ].join(' · ');
                  return CheckboxListTile(
                    value: _selected.contains(i),
                    onChanged: (v) => setState(
                      () => v == true ? _selected.add(i) : _selected.remove(i),
                    ),
                    title: Text(c.name),
                    subtitle: subtitle.isEmpty ? null : Text(subtitle),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: _selected.isEmpty
                    ? null
                    : () {
                        final ctrl = ref.read(appProvider.notifier);
                        for (final i in _selected) {
                          final c = widget.candidates[i];
                          ctrl.saveClient(
                            Client(
                              id: '',
                              name: c.name,
                              company: c.company,
                              phone: c.phone,
                              email: c.email,
                            ),
                          );
                        }
                        final count = _selected.length;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('importContactsDone', {
                                'count': '$count',
                              }),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.download_rounded),
                label: Text(context.tr('importContacts')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
