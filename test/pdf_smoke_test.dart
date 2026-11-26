import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:invoice/core/models/models.dart';
import 'package:invoice/features/pdf/pdf_builder.dart';

import 'seed.dart';

void main() {
  test('generate sample PDFs', () async {
    final en = seedState();
    final ar = seedState(arabic: true);
    final docEn = en.documents.first;
    final docAr = ar.documents.first;
    final pdfEn = await PdfBuilder.build(
        doc: docEn, business: en.business, appLocale: 'en');
    final pdfAr = await PdfBuilder.build(
        doc: docAr, business: ar.business, appLocale: 'ar');
    File('/tmp/invoice_sample_en.pdf').writeAsBytesSync(pdfEn);
    File('/tmp/invoice_sample_ar.pdf').writeAsBytesSync(pdfAr);
    // also each template style once (EN)
    for (final t in ['modern', 'minimal', 'bold', 'elegant', 'compact']) {
      final b = en.business.copyWith(templateId: t);
      final bytes =
          await PdfBuilder.build(doc: docEn, business: b, appLocale: 'en');
      File('/tmp/invoice_sample_$t.pdf').writeAsBytesSync(bytes);
    }
  });
}
