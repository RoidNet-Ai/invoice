import '../models/models.dart';

/// The status chip sits on a document whose own name has a gender, and in the
/// Romance languages and Arabic the participle has to agree with it: a
/// "Factura" is "Pagada", a "Recibo" is "Pagado". The l10n table carries one
/// form per status, so this table adds the agreement.
enum DocGender { masculine, feminine }

DocGender docTypeGender(String languageCode, DocType type) {
  // Only the languages whose status participles inflect are listed; every
  // other language falls through to the single form in the l10n table.
  final table = _gender[languageCode];
  if (table == null) return DocGender.masculine;
  return table[type] ?? DocGender.masculine;
}

/// The status label for this document, or null when the language does not
/// inflect and the caller should use the l10n table.
String? agreedStatusLabel(
  String languageCode,
  DocStatus status,
  DocGender gender, {
  bool overdue = false,
}) {
  final forms = _forms[languageCode];
  if (forms == null) return null;
  final pair = forms[overdue ? 'overdue' : status.name];
  if (pair == null) return null;
  return gender == DocGender.feminine ? pair.$2 : pair.$1;
}

const _gender = <String, Map<DocType, DocGender>>{
  'es': {
    DocType.invoice: DocGender.feminine, // Factura
    DocType.estimate: DocGender.masculine, // Presupuesto
    DocType.receipt: DocGender.masculine, // Recibo
    DocType.proforma: DocGender.feminine, // Proforma
    DocType.purchaseOrder: DocGender.feminine, // Orden de compra
  },
  'fr': {
    DocType.invoice: DocGender.feminine, // Facture
    DocType.estimate: DocGender.masculine, // Devis
    DocType.receipt: DocGender.masculine, // Reçu
    DocType.proforma: DocGender.feminine, // Proforma
    DocType.purchaseOrder: DocGender.masculine, // Bon de commande
  },
  'pt': {
    DocType.invoice: DocGender.feminine, // Fatura
    DocType.estimate: DocGender.masculine, // Orçamento
    DocType.receipt: DocGender.masculine, // Recibo
    DocType.proforma: DocGender.feminine, // Proforma
    DocType.purchaseOrder: DocGender.feminine, // Ordem de compra
  },
  'ar': {
    DocType.invoice: DocGender.feminine, // فاتورة
    DocType.estimate: DocGender.masculine, // عرض سعر
    DocType.receipt: DocGender.masculine, // إيصال
    DocType.proforma: DocGender.feminine, // فاتورة أولية
    DocType.purchaseOrder: DocGender.masculine, // أمر شراء
  },
};

/// (masculine, feminine) per status key. A status that does not inflect
/// carries the same word twice so the lookup stays uniform.
const _forms = <String, Map<String, (String, String)>>{
  'es': {
    'draft': ('Borrador', 'Borrador'),
    'sent': ('Enviado', 'Enviada'),
    'partiallyPaid': ('Pagado parcial', 'Pagada parcial'),
    'paid': ('Pagado', 'Pagada'),
    'accepted': ('Aceptado', 'Aceptada'),
    'declined': ('Rechazado', 'Rechazada'),
    'issued': ('Emitido', 'Emitida'),
    'cancelled': ('Anulado', 'Anulada'),
    'overdue': ('Vencido', 'Vencida'),
  },
  'fr': {
    'draft': ('Brouillon', 'Brouillon'),
    'sent': ('Envoyé', 'Envoyée'),
    'partiallyPaid': ('Partiellement payé', 'Partiellement payée'),
    'paid': ('Payé', 'Payée'),
    'accepted': ('Accepté', 'Acceptée'),
    'declined': ('Refusé', 'Refusée'),
    'issued': ('Émis', 'Émise'),
    'cancelled': ('Annulé', 'Annulée'),
    'overdue': ('En retard', 'En retard'),
  },
  'pt': {
    'draft': ('Rascunho', 'Rascunho'),
    'sent': ('Enviado', 'Enviada'),
    'partiallyPaid': ('Pago parcial', 'Paga parcial'),
    'paid': ('Pago', 'Paga'),
    'accepted': ('Aceito', 'Aceita'),
    'declined': ('Recusado', 'Recusada'),
    'issued': ('Emitido', 'Emitida'),
    'cancelled': ('Cancelado', 'Cancelada'),
    'overdue': ('Vencido', 'Vencida'),
  },
  'ar': {
    'draft': ('مسودة', 'مسودة'),
    'sent': ('مُرسل', 'مُرسلة'),
    'partiallyPaid': ('مدفوع جزئياً', 'مدفوعة جزئياً'),
    'paid': ('مدفوع', 'مدفوعة'),
    'accepted': ('مقبول', 'مقبولة'),
    'declined': ('مرفوض', 'مرفوضة'),
    'issued': ('صادر', 'صادر'),
    'cancelled': ('ملغى', 'ملغاة'),
    'overdue': ('متأخر', 'متأخرة'),
  },
};
