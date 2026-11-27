import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/premium/pro_controller.dart';
import '../../core/store/app_store.dart';
import 'pdf_builder.dart';

/// Live PDF preview with share/print actions (via the printing plugin).
class PdfPreviewPage extends ConsumerWidget {
  const PdfPreviewPage({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final docs =
        state.documents.where((d) => d.id == docId).toList();
    if (docs.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Icon(Icons.error_outline_rounded)),
      );
    }
    final doc = docs.first;
    return Scaffold(
      appBar: AppBar(title: Text(doc.number)),
      body: PdfPreview(
        build: (_) => PdfBuilder.build(
          doc: doc,
          business: state.business,
          appLocale: Localizations.localeOf(context).languageCode,
          watermark: pdfHasWatermark(ref.read(proProvider).isPro),
        ),
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
        pdfFileName: '${doc.number}.pdf',
        loadingWidget: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

/// Builds the PDF and opens the system share sheet directly.
Future<void> shareDocPdf({
  required String docId,
  required WidgetRef ref,
  required String appLocale,
}) async {
  final state = ref.read(appProvider);
  final docs = state.documents.where((d) => d.id == docId).toList();
  if (docs.isEmpty) return;
  final doc = docs.first;
  final bytes = await PdfBuilder.build(
    doc: doc,
    business: state.business,
    appLocale: appLocale,
    watermark: pdfHasWatermark(ref.read(proProvider).isPro),
  );
  await Printing.sharePdf(bytes: bytes, filename: '${doc.number}.pdf');
}
