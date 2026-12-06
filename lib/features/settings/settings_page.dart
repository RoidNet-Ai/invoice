import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/notifications/reminder_service.dart';
import '../../core/config/iap_config.dart';
import '../../core/premium/pro_controller.dart';
import '../../core/store/app_store.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    Widget header(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: SafeArea(
        child: ListView(
          children: [
            header(context.tr('sectionBusiness')),
            ListTile(
              leading: const Icon(Icons.storefront_rounded),
              title: Text(context.tr('businessProfile')),
              subtitle: Text(context.tr('businessProfileSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings/business'),
            ),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(context.tr('documentDefaults')),
              subtitle: Text(context.tr('documentDefaultsSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings/defaults'),
            ),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: Text(context.tr('designAndTemplates')),
              subtitle: Text(context.tr('designAndTemplatesSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings/design'),
            ),
            ListTile(
              leading: const Icon(Icons.autorenew_rounded),
              title: Text(context.tr('recurringTitle')),
              subtitle: Text(context.tr('recurringSettingsSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings/recurring'),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notification_important_outlined),
              title: Text(context.tr('remindersTitle')),
              subtitle: Text(context.tr('remindersSub')),
              value: app.remindersEnabled,
              onChanged: (v) async {
                if (v) {
                  final granted = await ReminderService.instance
                      .requestPermission();
                  if (!granted) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.tr('remindersDenied'))),
                      );
                    }
                    return;
                  }
                } else {
                  await ReminderService.instance.cancelAll();
                }
                ref.read(appProvider.notifier).setRemindersEnabled(v);
              },
            ),
            ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: Text(context.tr('backupAndRestore')),
              subtitle: Text(context.tr('backupAndRestoreSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings/backup'),
            ),
            header(context.tr('sectionGeneral')),
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: Text(context.tr('language')),
              subtitle: Text(switch (app.localeCode) {
                'en' => context.tr('langEn'),
                'ar' => context.tr('langAr'),
                'tr' => context.tr('langTr'),
                'es' => context.tr('langEs'),
                'de' => context.tr('langDe'),
                'fr' => context.tr('langFr'),
                'pt' => context.tr('langPt'),
                _ => context.tr('langSystem'),
              }),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.localeCode,
                      onChanged: (v) {
                        ctrl.setLocale(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('langSystem')),
                          ),
                          RadioListTile<String>(
                            value: 'en',
                            title: Text(context.tr('langEn')),
                          ),
                          RadioListTile<String>(
                            value: 'ar',
                            title: Text(context.tr('langAr')),
                          ),
                          RadioListTile<String>(
                            value: 'tr',
                            title: Text(context.tr('langTr')),
                          ),
                          RadioListTile<String>(
                            value: 'es',
                            title: Text(context.tr('langEs')),
                          ),
                          RadioListTile<String>(
                            value: 'de',
                            title: Text(context.tr('langDe')),
                          ),
                          RadioListTile<String>(
                            value: 'fr',
                            title: Text(context.tr('langFr')),
                          ),
                          RadioListTile<String>(
                            value: 'pt',
                            title: Text(context.tr('langPt')),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(context.tr('theme')),
              subtitle: Text(switch (app.themeCode) {
                'light' => context.tr('themeLight'),
                'dark' => context.tr('themeDark'),
                _ => context.tr('themeSystem'),
              }),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.themeCode,
                      onChanged: (v) {
                        ctrl.setTheme(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('themeSystem')),
                          ),
                          RadioListTile<String>(
                            value: 'light',
                            title: Text(context.tr('themeLight')),
                          ),
                          RadioListTile<String>(
                            value: 'dark',
                            title: Text(context.tr('themeDark')),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.workspace_premium_rounded),
              title: Text(context.tr('premium')),
              subtitle: Text(
                IAPConfig.paymentsEnabled && ref.watch(proProvider).isPro
                    ? context.tr('proActiveSub')
                    : context.tr('premiumSub'),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(
                IAPConfig.paymentsEnabled ? '/paywall' : '/premium',
              ),
            ),
            header(context.tr('sectionSupport')),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: Text(context.tr('rateApp')),
              onTap: () async {
                final review = InAppReview.instance;
                if (await review.isAvailable()) {
                  await review.requestReview();
                } else {
                  await review.openStoreListing(
                    appStoreId: AppConfig.appStoreId,
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(context.tr('shareApp')),
              onTap: () {
                final box = context.findRenderObject() as RenderBox?;
                SharePlus.instance.share(
                  ShareParams(
                    text: context.tr('shareText', {
                      'name': context.tr('appName'),
                      'url': Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl,
                    }),
                    sharePositionOrigin: box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: Text(context.tr('feedback')),
              onTap: () => _feedbackSheet(context),
            ),
            ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: Text(context.tr('ourApps')),
              onTap: () => _open(AppConfig.ourAppsUrl),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(context.tr('ourChannel')),
              subtitle: Text(context.tr('ourChannelSub')),
              onTap: () => _open(AppConfig.whatsappChannelUrl),
            ),
            header(context.tr('sectionLegal')),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.tr('privacyPolicy')),
              onTap: () => _open(AppConfig.privacyPolicyUrl),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.tr('termsOfUse')),
              onTap: () => _open(AppConfig.termsOfUseUrl),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_rounded),
              title: Text(context.tr('licenses')),
              onTap: () => showLicensePage(
                context: context,
                applicationName: context.tr('appName'),
              ),
            ),
            // ── Developer branding card (RoidNet standard) ──
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('developedBy'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('customAppPitch'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _open(AppConfig.getWhatsappUrl(lang)),
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: Text(context.tr('contactWhatsapp')),
                          ),
                          TextButton.icon(
                            onPressed: () => _open(AppConfig.roidnetUrl),
                            icon: const Icon(Icons.public_rounded, size: 18),
                            label: Text(context.tr('website')),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snap) => Text(
                          context.tr('version', {
                            'version': snap.hasData
                                ? '${snap.data!.version}+${snap.data!.buildNumber}'
                                : '—',
                          }),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _feedbackSheet(BuildContext context) async {
    final controller = TextEditingController();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('feedback'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(hintText: context.tr('feedbackHint')),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                // Feedback goes to RoidNet support email via the user's
                // mail client: no backend, no account needed.
                final uri = Uri(
                  scheme: 'mailto',
                  path: AppConfig.supportEmail,
                  queryParameters: {
                    'subject': '${AppConfig.appNameEn} feedback',
                    'body': text,
                  },
                );
                await launchUrl(uri);
                if (context.mounted) Navigator.pop(context, true);
              },
              child: Text(context.tr('send')),
            ),
          ],
        ),
      ),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('feedbackThanks'))));
    }
  }
}
