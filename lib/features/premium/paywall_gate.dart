import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/iap_config.dart';
import '../../core/store/app_store.dart';
import '../../core/models/models.dart';
import '../../core/premium/pro_controller.dart';
import '../documents/document_editor_page.dart';
import 'paywall_page.dart';

/// Free-tier gate for creating invoices: at the 4th invoice of the month
/// (free limit reached) the paywall replaces the editor outright.
class NewDocumentGate extends ConsumerWidget {
  const NewDocumentGate({super.key, required this.docType});

  final DocType docType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (docType == DocType.invoice &&
        !canCreateInvoice(
          ref.read(proProvider).isPro,
          ref.read(appProvider).documents,
          bonus: rewardedBonusInvoices,
        )) {
      return const PaywallPage(trigger: PaywallTrigger.freeLimit);
    }
    return DocumentEditorPage(docType: docType);
  }
}

/// Soft value-moment paywall shown once per session before PDF export/share
/// on the free plan. Returns true when the export may proceed (always, once
/// the sheet is closed); Pro users and pre-monetization builds skip it.
bool _pdfPaywallShownThisSession = false;

Future<void> maybeShowPdfPaywall(BuildContext context, WidgetRef ref) async {
  if (!IAPConfig.paymentsEnabled) return;
  if (ref.read(proProvider).isPro) return;
  if (_pdfPaywallShownThisSession) return;
  _pdfPaywallShownThisSession = true;
  await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const PaywallPage(trigger: PaywallTrigger.pdfExport),
    ),
  );
}
