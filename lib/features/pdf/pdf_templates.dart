import 'package:material_ui/material_ui.dart';

/// Catalog of PDF templates. Each template is a layout style applied by the
/// PDF builder; all templates are original RoidNet designs.
class PdfTemplateDef {
  const PdfTemplateDef(this.id, this.nameKey, this.style);

  final String id;

  /// Key into the strings table for the localized template name.
  final String nameKey;
  final PdfTemplateStyle style;
}

enum PdfTemplateStyle { classic, modern, minimal, bold, elegant, compact }

const List<PdfTemplateDef> kPdfTemplates = [
  PdfTemplateDef('classic', 'templateClassic', PdfTemplateStyle.classic),
  PdfTemplateDef('modern', 'templateModern', PdfTemplateStyle.modern),
  PdfTemplateDef('minimal', 'templateMinimal', PdfTemplateStyle.minimal),
  PdfTemplateDef('bold', 'templateBold', PdfTemplateStyle.bold),
  PdfTemplateDef('elegant', 'templateElegant', PdfTemplateStyle.elegant),
  PdfTemplateDef('compact', 'templateCompact', PdfTemplateStyle.compact),
];

PdfTemplateDef pdfTemplateById(String id) => kPdfTemplates.firstWhere(
      (t) => t.id == id,
      orElse: () => kPdfTemplates.first,
    );

/// Ten accent colors offered in Design settings.
const List<Color> kAccentColors = [
  Color(0xFF1B5E20), // deep green (default)
  Color(0xFF0D47A1), // deep blue
  Color(0xFF004D40), // teal
  Color(0xFF4A148C), // deep purple
  Color(0xFF880E4F), // berry
  Color(0xFFB71C1C), // deep red
  Color(0xFFE65100), // burnt orange
  Color(0xFF3E2723), // coffee
  Color(0xFF263238), // slate
  Color(0xFF1A237E), // indigo
];

/// Small schematic preview of a template layout for the template picker.
class TemplateMiniPreview extends StatelessWidget {
  const TemplateMiniPreview({super.key, required this.template});

  final PdfTemplateDef template;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final paper = Colors.white;
    final line = Colors.blueGrey.shade200;

    Widget bar(double w,
            {double h = 4, Color? color, double gap = 2}) =>
        Container(
          width: w,
          height: h,
          margin: EdgeInsets.only(bottom: gap),
          decoration: BoxDecoration(
            color: color ?? line,
            borderRadius: BorderRadius.circular(1),
          ),
        );

    final List<Widget> content = switch (template.style) {
      PdfTemplateStyle.bold => [
          Container(
            height: 22,
            width: double.infinity,
            color: accent,
            margin: const EdgeInsets.only(bottom: 4),
          ),
          bar(50),
          bar(34),
          const Spacer(),
          Container(height: 14, width: double.infinity, color: accent),
        ],
      PdfTemplateStyle.modern => [
          Container(
            height: 16,
            width: double.infinity,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.25),
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(6)),
            ),
            margin: const EdgeInsets.only(bottom: 4),
          ),
          bar(44),
          bar(60),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              height: 16,
              width: 34,
              color: accent,
            ),
          ),
        ],
      PdfTemplateStyle.minimal => [
          bar(56, color: Colors.black87, h: 5),
          bar(30),
          const SizedBox(height: 8),
          bar(double.infinity, h: 1, color: Colors.black87),
          const SizedBox(height: 6),
          bar(70),
          bar(70),
          const Spacer(),
          bar(34, color: Colors.black87),
        ],
      PdfTemplateStyle.elegant => [
          Align(child: bar(50, color: accent, h: 6)),
          Align(child: bar(36)),
          const SizedBox(height: 6),
          bar(double.infinity, h: 1, color: accent),
          bar(double.infinity, h: 1, color: accent, gap: 6),
          bar(70),
          bar(70),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: bar(40, color: accent, h: 6),
          ),
        ],
      PdfTemplateStyle.compact => [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [bar(40, color: accent, h: 5), bar(24)],
          ),
          bar(80, h: 1),
          bar(80, h: 1),
          bar(80, h: 1),
          bar(80, h: 1),
          bar(80, h: 1),
          const Spacer(),
          bar(80, h: 1, color: accent),
        ],
      PdfTemplateStyle.classic => [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [bar(36, color: accent, h: 6), bar(28, h: 6)],
          ),
          const SizedBox(height: 6),
          Container(
            height: 10,
            width: double.infinity,
            color: accent,
            margin: const EdgeInsets.only(bottom: 4),
          ),
          bar(80, h: 1),
          bar(80, h: 1),
          bar(80, h: 1),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: bar(40, color: accent, h: 6),
          ),
        ],
    };

    return Container(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: content,
      ),
    );
  }
}
