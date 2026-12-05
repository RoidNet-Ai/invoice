import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';

class BusinessProfilePage extends ConsumerStatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  ConsumerState<BusinessProfilePage> createState() =>
      _BusinessProfilePageState();
}

class _BusinessProfilePageState extends ConsumerState<BusinessProfilePage> {
  final _name = TextEditingController();
  final _owner = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _taxId = TextEditingController();
  final _website = TextEditingController();
  String? _logoPath;
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _owner,
      _email,
      _phone,
      _address,
      _taxId,
      _website,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
    );
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final ext = picked.path.split('.').last;
    final saved = await File(picked.path)
        .copy('${dir.path}/business_logo.$ext');
    setState(() => _logoPath = saved.path);
  }

  void _save() {
    final current = ref.read(appProvider).business;
    ref
        .read(appProvider.notifier)
        .saveBusiness(
          current.copyWith(
            name: _name.text.trim(),
            owner: _owner.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
            taxId: _taxId.text.trim(),
            website: _website.text.trim(),
            logoPath: () => _logoPath,
          ),
        );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('businessSaved'))));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    if (!_loaded) {
      _loaded = true;
      final b = app.business;
      _name.text = b.name;
      _owner.text = b.owner;
      _email.text = b.email;
      _phone.text = b.phone;
      _address.text = b.address;
      _taxId.text = b.taxId;
      _website.text = b.website;
      _logoPath = b.logoPath;
    }
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('businessProfile'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            // Logo picker
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickLogo,
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      backgroundImage:
                          _logoPath != null && File(_logoPath!).existsSync()
                          ? FileImage(File(_logoPath!))
                          : null,
                      child: _logoPath == null
                          ? Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 36,
                              color: theme.colorScheme.onPrimaryContainer,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: _pickLogo,
                        child: Text(context.tr('pickLogo')),
                      ),
                      if (_logoPath != null)
                        TextButton(
                          onPressed: () => setState(() => _logoPath = null),
                          child: Text(context.tr('removeLogo')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: context.tr('businessName'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _owner,
              decoration: InputDecoration(labelText: context.tr('yourName')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: context.tr('email')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: context.tr('phone')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _address,
              maxLines: 2,
              decoration: InputDecoration(labelText: context.tr('address')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _taxId,
              decoration: InputDecoration(labelText: context.tr('taxId')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _website,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: context.tr('website')),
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
