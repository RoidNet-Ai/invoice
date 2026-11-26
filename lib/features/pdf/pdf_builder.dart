import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/money.dart';
import 'pdf_templates.dart';

/// Renders an invoice/estimate/receipt as a branded PDF.
/// Fully offline: fonts are bundled Almarai (OFL), all data is local.
class PdfBuilder {
  PdfBuilder._();

  static bool _dateDataReady = false;

  static Future<pw.Font> _loadFont(String file) async {
    try {
      return pw.Font.ttf(
          await rootBundle.load('assets/fonts/almarai/$file'));
    } catch (_) {
      final bytes = await File('assets/fonts/almarai/$file').readAsBytes();
      return pw.Font.ttf(bytes.buffer.asByteData());
    }
  }

  /// [appLocale] is the app's current language code ('en'/'ar'); the
  /// business profile's pdfLanguage setting ('auto'/'en'/'ar') wins.
  static Future<Uint8List> build({
    required InvoiceDocument doc,
    required BusinessProfile business,
    required String appLocale,
  }) async {
    if (!_dateDataReady) {
      try {
        await initializeDateFormatting('ar');
        await initializeDateFormatting('en');
      } catch (_) {}
      _dateDataReady = true;
    }

    final pdfLang = business.pdfLanguage == 'auto'
        ? (appLocale == 'ar' ? 'ar' : 'en')
        : business.pdfLanguage;
    final arabic = pdfLang == 'ar';
    final strings = Strings(pdfLang);
    String s(String key) => strings.t(key);

    final template = pdfTemplateById(business.templateId);
    final regular = await _loadFont('Almarai-Regular.ttf');
    final bold = await _loadFont('Almarai-Bold.ttf');
    final extraBold = await _loadFont('Almarai-ExtraBold.ttf');

    String money(double amount) => formatMoney(amount, doc.currency, pdfLang);
    String date(String key) => formatDate(key, pdfLang);
    String qty(double q) =>
        q == q.roundToDouble() ? q.toInt().toString() : q.toString();

    final accent = PdfColor.fromInt(template.style == PdfTemplateStyle.minimal
        ? 0xFF212121
        : business.accentColor);
    const ink = PdfColor.fromInt(0xFF1A1A1A);
    const grey = PdfColor.fromInt(0xFF6B7280);
    final a = business.accentColor;
    int ch(int shift) => (a >> shift) & 0xFF;
    int tintCh(int c) => c + ((255 - c) * 0.88).round();
    final accentTint = PdfColor.fromInt((0xFF << 24) |
        (tintCh(ch(16)) << 16) |
        (tintCh(ch(8)) << 8) |
        tintCh(ch(0)));

    pw.TextStyle st({
      double size = 10,
      PdfColor color = ink,
      pw.Font? font,
    }) =>
        pw.TextStyle(font: font ?? regular, fontSize: size, color: color);

    final dir = arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;
    final align = arabic ? pw.Alignment.centerRight : pw.Alignment.centerLeft;

    pw.Text t(
      String text, {
      double size = 10,
      PdfColor color = ink,
      pw.Font? font,
      pw.TextAlign? textAlign,
    }) =>
        pw.Text(
          text,
          textDirection: dir,
          textAlign:
              textAlign ?? (arabic ? pw.TextAlign.right : pw.TextAlign.left),
          style: st(size: size, color: color, font: font),
        );

    final docTypeLabel = switch (doc.type) {
      DocType.invoice => s('pdfInvoice'),
      DocType.estimate => s('pdfEstimate'),
      DocType.receipt => s('pdfReceipt'),
    };

    final style = template.style;
    final isMinimal = style == PdfTemplateStyle.minimal;
    final isBold = style == PdfTemplateStyle.bold;
    final isModern = style == PdfTemplateStyle.modern;
    final isElegant = style == PdfTemplateStyle.elegant;
    final isCompact = style == PdfTemplateStyle.compact;
    final fontScale = isCompact ? 0.85 : 1.0;

    pw.Widget headerBlock() {
      final title = pw.Text(
        docTypeLabel,
        textDirection: dir,
        textAlign: arabic ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          font: isBold || isModern ? extraBold : bold,
          fontSize: (isBold ? 30 : 24) * fontScale,
          color: isBold ? PdfColors.white : (isMinimal ? ink : accent),
        ),
      );

      final metaColor = isBold ? PdfColors.white : grey;
      final meta = pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          t(doc.number,
              size: 12 * fontScale,
              font: bold,
              color: isBold ? PdfColors.white : ink),
          pw.SizedBox(height: 2),
          t('${s('pdfIssueDate')}: ${date(doc.issueDate)}',
              size: 9 * fontScale, color: metaColor),
          if (doc.dueDate.isNotEmpty)
            t('${s('pdfDueDate')}: ${date(doc.dueDate)}',
                size: 9 * fontScale, color: metaColor),
        ],
      );

      pw.Widget? logo;
      final logoPath = business.logoPath;
      if (logoPath != null && logoPath.isNotEmpty) {
        try {
          final bytes = File(logoPath).readAsBytesSync();
          logo = pw.Image(pw.MemoryImage(bytes),
              height: isCompact ? 34 : 48);
        } catch (_) {
          logo = null;
        }
      }

      final inner = pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logo != null && !arabic) ...[logo, pw.SizedBox(width: 16)],
          pw.Expanded(child: pw.Align(alignment: align, child: title)),
          if (logo != null && arabic) ...[logo, pw.SizedBox(width: 16)],
          meta,
        ],
      );

      if (isBold) {
        return pw.Container(
          color: accent,
          padding: const pw.EdgeInsets.all(24),
          child: inner,
        );
      }
      if (isModern) {
        return pw.Container(
          color: accentTint,
          padding: const pw.EdgeInsets.all(20),
          child: inner,
        );
      }
      if (isElegant) {
        return pw.Column(children: [
          pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 12),
              child: inner),
          pw.Container(height: 1.5, color: accent),
          pw.SizedBox(height: 1.5),
          pw.Container(height: 0.5, color: accent),
        ]);
      }
      return pw.Container(
        padding: pw.EdgeInsets.only(bottom: isMinimal ? 8 : 12),
        decoration: pw.BoxDecoration(
          border: isMinimal
              ? null
              : pw.Border(
                  bottom: pw.BorderSide(color: accent, width: 2)),
        ),
        child: inner,
      );
    }

    pw.Widget partyBlock(String title, List<String> lines) {
      final visible = lines.where((e) => e.trim().isNotEmpty).toList();
      if (visible.isEmpty) return pw.Expanded(child: pw.SizedBox());
      return pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            t(title,
                size: 8 * fontScale,
                color: isMinimal ? ink : accent,
                font: bold),
            pw.SizedBox(height: 4),
            ...visible.map((line) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 1.5),
                child: t(line, size: 9.5 * fontScale))),
          ],
        ),
      );
    }

    pw.Widget partiesRow() {
      final fromLines = [
        business.name,
        business.address,
        business.phone,
        business.email,
        business.website,
        if (business.taxId.isNotEmpty) '${s('taxId')}: ${business.taxId}',
      ];
      final toLines = [
        doc.clientName,
        doc.clientCompany,
        doc.clientAddress,
        doc.clientPhone,
        doc.clientEmail,
      ];
      final blocks = [
        partyBlock(s('pdfFrom'), fromLines),
        pw.SizedBox(width: 24),
        partyBlock(s('pdfBillTo'), toLines),
      ];
      return pw.Padding(
        padding: pw.EdgeInsets.symmetric(vertical: 16 * fontScale),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: blocks,
        ),
      );
    }

    pw.Widget itemsTable() {
      final headers = [
        s('pdfItem'),
        s('pdfQty'),
        s('pdfPrice'),
        s('pdfAmount'),
      ];
      final headerBg = switch (style) {
        PdfTemplateStyle.minimal => PdfColors.white,
        PdfTemplateStyle.elegant => PdfColors.white,
        PdfTemplateStyle.modern => accentTint,
        PdfTemplateStyle.compact => accentTint,
        _ => accent,
      };
      final headerColor = switch (style) {
        PdfTemplateStyle.minimal => ink,
        PdfTemplateStyle.elegant => accent,
        PdfTemplateStyle.modern => ink,
        PdfTemplateStyle.compact => ink,
        _ => PdfColors.white,
      };

      List<pw.Widget> headerCells() => headers
          .map((h) => pw.Padding(
                padding: pw.EdgeInsets.symmetric(
                    vertical: 6 * fontScale, horizontal: 6),
                child:
                    t(h, size: 9 * fontScale, color: headerColor, font: bold),
              ))
          .toList();

      final rows = <pw.TableRow>[
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: headerBg,
            border: (isMinimal || isElegant)
                ? pw.Border(
                    bottom: pw.BorderSide(color: accent, width: 1.2))
                : null,
          ),
          children: arabic ? headerCells().reversed.toList() : headerCells(),
        ),
      ];

      for (final item in doc.items) {
        final cells = [
          item.description,
          qty(item.quantity),
          money(item.unitPrice),
          money(item.total),
        ];
        rows.add(pw.TableRow(
          decoration: const pw.BoxDecoration(
            border: pw.Border(
                bottom: pw.BorderSide(
                    color: PdfColor.fromInt(0xFFE5E7EB), width: 0.5)),
          ),
          children: (arabic ? cells.reversed.toList() : cells)
              .map((c) => pw.Padding(
                    padding: pw.EdgeInsets.symmetric(
                        vertical: (isCompact ? 4 : 7) * fontScale,
                        horizontal: 6),
                    child: t(c, size: 9.5 * fontScale),
                  ))
              .toList(),
        ));
      }

      return pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(3),
          1: pw.FlexColumnWidth(1),
          2: pw.FlexColumnWidth(1.4),
          3: pw.FlexColumnWidth(1.4),
        },
        children: rows,
      );
    }

    pw.Widget totalsBlock() {
      pw.Widget row(String label, String value,
          {bool strong = false, bool colored = false}) {
        return pw.Padding(
          padding: pw.EdgeInsets.symmetric(
              vertical: (isCompact ? 2 : 4) * fontScale, horizontal: 6),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              t(label,
                  size: (strong ? 12 : 10) * fontScale,
                  font: strong ? extraBold : (colored ? bold : regular),
                  color: colored ? PdfColors.white : ink),
              t(value,
                  size: (strong ? 12 : 10) * fontScale,
                  font: strong ? extraBold : (colored ? bold : regular),
                  color: colored ? PdfColors.white : ink),
            ],
          ),
        );
      }

      final children = <pw.Widget>[
        row(s('pdfSubtotal'), money(doc.subtotal)),
        if (doc.discountAmount > 0)
          row(s('pdfDiscount'), '- ${money(doc.discountAmount)}'),
        if (doc.taxRate > 0)
          row(
              strings.t('pdfTax', {
                'rate': doc.taxRate.toStringAsFixed(
                    doc.taxRate == doc.taxRate.roundToDouble() ? 0 : 2)
              }),
              money(doc.taxAmount)),
        if (doc.shipping > 0) row(s('pdfShipping'), money(doc.shipping)),
      ];

      if (isBold || isModern) {
        children.add(pw.Container(
          color: accent,
          margin: const pw.EdgeInsets.only(top: 4),
          child: row(s('pdfTotal'), money(doc.total),
              strong: true, colored: true),
        ));
      } else {
        children.add(pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border(
                top: pw.BorderSide(color: accent, width: 1.2),
                bottom: pw.BorderSide(color: accent, width: 1.2)),
          ),
          margin: const pw.EdgeInsets.only(top: 4),
          child: row(s('pdfTotal'), money(doc.total), strong: true),
        ));
      }

      if (doc.type == DocType.invoice && doc.amountPaid > 0) {
        children.add(pw.SizedBox(height: 2));
        children.add(row(s('pdfAmountPaid'), money(doc.amountPaid)));
        if (doc.balanceDue > 0.0001) {
          children.add(pw.Container(
            color: isBold ? null : accentTint,
            margin: const pw.EdgeInsets.only(top: 2),
            child: row(s('pdfBalanceDue'), money(doc.balanceDue),
                strong: true),
          ));
        }
      }

      return pw.Align(
        alignment:
            arabic ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        child: pw.Container(
          width: 240,
          margin: pw.EdgeInsets.only(top: 10 * fontScale),
          child: pw.Column(children: children),
        ),
      );
    }

    pw.Widget paidBlock() {
      if (doc.type != DocType.receipt) return pw.SizedBox();
      return pw.Container(
        margin: const pw.EdgeInsets.only(top: 18),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                  horizontal: 18, vertical: 8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: accent, width: 2),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                s('paidStamp'),
                textDirection: dir,
                style: pw.TextStyle(
                    font: extraBold,
                    fontSize: 16 * fontScale,
                    color: accent),
              ),
            ),
            pw.SizedBox(height: 6),
            t(s('pdfPaymentReceived'), size: 9 * fontScale, color: grey),
          ],
        ),
      );
    }

    pw.Widget notesBlock() {
      final widgets = <pw.Widget>[];
      void section(String title, String body) {
        if (body.trim().isEmpty) return;
        widgets.add(pw.Padding(
          padding: pw.EdgeInsets.only(top: 14 * fontScale),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              t(title,
                  size: 9 * fontScale,
                  color: isMinimal ? ink : accent,
                  font: bold),
              pw.SizedBox(height: 3),
              t(body, size: 9 * fontScale, color: grey),
            ],
          ),
        ));
      }

      section(s('pdfNotes'), doc.notes);
      section(s('pdfTerms'), doc.terms);
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: widgets,
      );
    }

    final contentPadding = (isBold || isModern)
        ? const pw.EdgeInsets.fromLTRB(40, 8, 40, 0)
        : pw.EdgeInsets.zero;

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: (isBold || isModern)
              ? pw.EdgeInsets.zero
              : pw.EdgeInsets.all(isCompact ? 28 : 40),
          textDirection: dir,
        ),
        header: (context) => context.pageNumber == 1
            ? ((isBold || isModern)
                ? pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(40, 40, 40, 0),
                    child: headerBlock())
                : headerBlock())
            : pw.Padding(
                padding: (isBold || isModern)
                    ? const pw.EdgeInsets.fromLTRB(40, 28, 40, 0)
                    : const pw.EdgeInsets.only(bottom: 12),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    t('$docTypeLabel ${doc.number}',
                        size: 9 * fontScale, color: grey),
                    t(business.name, size: 9 * fontScale, color: grey),
                  ],
                ),
              ),
        footer: (context) => pw.Padding(
          padding: (isBold || isModern)
              ? const pw.EdgeInsets.fromLTRB(40, 0, 40, 24)
              : const pw.EdgeInsets.only(top: 12),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              t(s('pdfThankYou'), size: 8.5 * fontScale, color: grey),
              t('${context.pageNumber} / ${context.pagesCount}',
                  size: 8.5 * fontScale, color: grey),
            ],
          ),
        ),
        build: (context) => [
          pw.Padding(
            padding: contentPadding,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                partiesRow(),
                itemsTable(),
                totalsBlock(),
                pw.Align(
                    alignment: arabic
                        ? pw.Alignment.centerLeft
                        : pw.Alignment.centerRight,
                    child: paidBlock()),
                notesBlock(),
              ],
            ),
          ),
        ],
      ),
    );
    return pdf.save();
  }
}
