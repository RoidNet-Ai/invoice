import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/config/app_config.dart';
import '../../core/config/iap_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/premium/pro_controller.dart';

/// Why the paywall was shown, so the copy can meet the moment.
enum PaywallTrigger { onboarding, pdfExport, freeLimit, settings }

/// Full-screen Pro paywall (plan v2).
///
/// Monthly and yearly only, prices straight from the store. The trial line
/// shows only when the store product has a free intro offer. No countdowns,
/// no dark patterns: close is always visible, restore is always available.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.trigger = PaywallTrigger.settings});

  final PaywallTrigger trigger;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String _selected = IAPConfig.yearlyId;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Prices always come from the store (RevenueCat); nothing is invented.
    final ctrl = ref.read(proProvider.notifier);
    final yearlyPkg = ctrl.packageFor(IAPConfig.yearlyId);
    final monthlyPkg = ctrl.packageFor(IAPConfig.monthlyId);
    String priceOf(Package? p) => p?.storeProduct.priceString ?? '...';

    final yearly = priceOf(yearlyPkg);
    final monthly = priceOf(monthlyPkg);

    // Free-trial days only when the store product really carries a free intro.
    int? trialDays;
    final intro = yearlyPkg?.storeProduct.introductoryPrice;
    if (intro != null && intro.price == 0) {
      final n = intro.periodNumberOfUnits;
      trialDays = switch (intro.periodUnit) {
        PeriodUnit.day => n,
        PeriodUnit.week => n * 7,
        PeriodUnit.month => n * 30,
        PeriodUnit.year => n * 365,
        _ => null,
      };
    }

    String perMonth() {
      final p = yearlyPkg?.storeProduct;
      if (p == null) return '';
      final eq = (p.price / 12).toStringAsFixed(2);
      return context.tr('perMonthEquiv', {'price': '${p.currencyCode} $eq'});
    }

    Widget planCard({
      required String id,
      required String title,
      required String price,
      String? note,
      String? badge,
    }) {
      final selected = _selected == id;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _selected = id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                width: selected ? 2 : 1,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
              color: selected
                  ? theme.colorScheme.primaryContainer.withValues(alpha: .35)
                  : theme.colorScheme.surface,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            note,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final features = [
      (Icons.all_inclusive_rounded, context.tr('featureUnlimited')),
      (Icons.branding_watermark_outlined, context.tr('featureWatermark')),
      (Icons.palette_outlined, context.tr('featureDesign')),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: IconButton(
                tooltip: context.tr('cancel'),
                icon: const Icon(Icons.close_rounded),
                onPressed: _busy ? null : () => _close(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: 38,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.trigger == PaywallTrigger.freeLimit
                        ? context.tr('freeLimitTitle')
                        : context.tr('paywallTitle'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.trigger == PaywallTrigger.freeLimit
                        ? context.tr('freeLimitBody', {
                            'count': '${IAPConfig.freeMonthlyInvoiceLimit}',
                          })
                        : context.tr('paywallSubtitle'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ...features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(
                            f.$1,
                            size: 22,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              f.$2,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  planCard(
                    id: IAPConfig.yearlyId,
                    title: context.tr('planYearly'),
                    price: yearly,
                    note: [
                      if (perMonth().isNotEmpty) perMonth(),
                      if (trialDays != null)
                        context.tr('trialLine', {
                          'days': '$trialDays',
                          'price': yearly,
                        }),
                    ].join(' · '),
                    badge: context.tr('mostPopular'),
                  ),
                  planCard(
                    id: IAPConfig.monthlyId,
                    title: context.tr('planMonthly'),
                    price: monthly,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _busy || ctrl.packageFor(_selected) == null
                        ? null
                        : _buy,
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.tr('paywallCta')),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('paywallLegal'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () =>
                            launchUrl(Uri.parse(AppConfig.privacyPolicyUrl)),
                        child: Text(context.tr('privacyPolicy')),
                      ),
                      TextButton(
                        onPressed: () =>
                            launchUrl(Uri.parse(AppConfig.termsOfUseUrl)),
                        child: Text(context.tr('termsOfUse')),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _busy ? null : _restore,
                    child: Text(context.tr('paywallRestore')),
                  ),
                  if (widget.trigger == PaywallTrigger.pdfExport &&
                      FullScreenAds.instance.rewardedReady)
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _watchForExport,
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: Text(context.tr('rewardedWatermark')),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _watchForExport() async {
    final earned = await FullScreenAds.instance.showRewarded();
    if (!mounted) return;
    if (earned) {
      rewardedWatermarkFree = true;
      Navigator.of(context).pop(false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('rewardedUnavailable'))),
      );
    }
  }

  Future<void> _buy() async {
    final ctrl = ref.read(proProvider.notifier);
    final package = ctrl.packageFor(_selected);
    if (package == null) {
      // Store not connected yet (paymentsEnabled off / no offerings).
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _busy = true);
    try {
      final ok = await ctrl.purchase(package);
      if (ok && mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr('purchaseFailed'))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await ref.read(proProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr(ok ? 'restoreDone' : 'restoreNone'))),
    );
    if (ok) Navigator.of(context).pop(true);
  }

  bool _discountShown = false;

  /// Closing the first paywall immediately shows the discount offer with
  /// its real store price; closing that goes back/home (owner rule).
  Future<void> _close(BuildContext context) async {
    final welcome = ref.read(proProvider.notifier).welcomePackage;
    if (_discountShown || welcome == null) {
      Navigator.of(context).pop(false);
      return;
    }
    _discountShown = true;
    final price = welcome.storeProduct.priceString;
    final claim = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sheetContext.tr('welcomeTitle'),
              style: Theme.of(sheetContext).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              sheetContext.tr('welcomeBody', {'price': price}),
              style: Theme.of(sheetContext).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(true),
              child: Text(sheetContext.tr('welcomeCta')),
            ),
            TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(false),
              child: Text(sheetContext.tr('welcomeDecline')),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (claim == true) {
      setState(() => _busy = true);
      try {
        final ok = await ref.read(proProvider.notifier).purchase(welcome);
        if (ok && context.mounted) Navigator.of(context).pop(true);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('purchaseFailed'))),
          );
        }
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    } else if (context.mounted) {
      Navigator.of(context).pop(false);
    }
  }
}
