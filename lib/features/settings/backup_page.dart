import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';

/// Export/import of ALL app data as JSON. This is the no-lock-in promise:
/// the user's data is always theirs, offline, no account.
class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final json = ref.read(appProvider.notifier).exportJson();
    if (!context.mounted) return;
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final file = File('${dir.path}/invoice_backup_$stamp.json');
    await file.writeAsString(json);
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
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('exportDone'))));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('importConfirmTitle')),
        content: Text(context.tr('importConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('importAction')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked.isEmpty || !context.mounted) return;
    final path = picked.first.path;
    if (path == null || !context.mounted) return;

    bool ok = false;
    try {
      final raw = await File(path).readAsString();
      ok = await ref.read(appProvider.notifier).importJson(raw);
    } catch (_) {
      ok = false;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr(ok ? 'importDone' : 'importFailed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('backupAndRestore'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_open_rounded,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('noLockinNote'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.upload_rounded),
              title: Text(context.tr('exportData')),
              subtitle: Text(context.tr('exportDataSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _export(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: Text(context.tr('importData')),
              subtitle: Text(context.tr('importDataSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _import(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
