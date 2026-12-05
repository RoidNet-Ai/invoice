import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../pdf/pdf_templates.dart';

class DesignPage extends ConsumerWidget {
  const DesignPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('designAndTemplates'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 4),
              child: Text(
                context.tr('pdfTemplate'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            Text(
              context.tr('tapTemplateToPreview'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.72,
              children: kPdfTemplates.map((t) {
                final selected = app.business.templateId == t.id;
                return GestureDetector(
                  onTap: () {
                    ctrl.saveBusiness(app.business.copyWith(templateId: t.id));
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        width: selected ? 2 : 0.5,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Expanded(child: TemplateMiniPreview(template: t)),
                          const SizedBox(height: 6),
                          Text(
                            context.tr(t.nameKey),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: selected
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
              child: Text(
                context.tr('accentColor'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: kAccentColors.map((color) {
                final selected = app.business.accentColor == color.toARGB32();
                return GestureDetector(
                  onTap: () => ctrl.saveBusiness(
                    app.business.copyWith(accentColor: color.toARGB32()),
                  ),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: selected ? 3 : 1,
                        color: selected
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 22,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 4),
              child: Text(
                context.tr('pdfLanguage'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            RadioGroup<String>(
              groupValue: app.business.pdfLanguage,
              onChanged: (v) => ctrl.saveBusiness(
                app.business.copyWith(pdfLanguage: v ?? 'auto'),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'auto',
                    title: Text(context.tr('pdfLangAuto')),
                  ),
                  RadioListTile<String>(
                    value: 'en',
                    title: Text(context.tr('langEn')),
                  ),
                  RadioListTile<String>(
                    value: 'ar',
                    title: Text(context.tr('langAr')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 4),
              child: Text(
                context.tr('pageSize'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            RadioGroup<String>(
              groupValue: app.business.pageSize,
              onChanged: (v) => ctrl.saveBusiness(
                app.business.copyWith(pageSize: v ?? 'auto'),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'auto',
                    title: Text(context.tr('pageSizeAuto')),
                  ),
                  RadioListTile<String>(
                    value: 'a4',
                    title: Text(context.tr('pageSizeA4')),
                  ),
                  RadioListTile<String>(
                    value: 'letter',
                    title: Text(context.tr('pageSizeLetter')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
