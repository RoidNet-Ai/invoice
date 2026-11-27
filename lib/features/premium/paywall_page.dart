import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/iap_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/premium/pro_controller.dart';

/// Why the paywall was shown, so the copy can meet the moment.
enum PaywallTrigger { onboarding, pdfExport, freeLimit, settings }

/// Full-screen Pro paywall (plan v2).
///
/// Yearly is the default and carries the trial; weekly is the decoy, lifetime
/// the high one-time anchor. No fake countdowns, no dark patterns: the close
/// button is always visible, restore is always available.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.trigger = PaywallTrigger.settings});

  final PaywallTrigger trigger;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String _selected = IAPConfig.yearlyId;
  bool _showAllPlans = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Demo prices when the store isn't connected yet (paymentsEnabled=false
    // renders the paywall only for design review).
    String priceOf(String id, String fallback) {
      final p = ref.read(proProvider.notifier).packageFor(id);
      return p?.storeProduct.priceString ?? fallback;
    }

    final yearly = priceOf(IAPConfig.yearlyId, '\$39.99');
    final weekly = priceOf(IAPConfig.weeklyId, '\$4.99');
    final monthly = priceOf(IAPConfig.monthlyId, '\$9.99');
    final lifetime = priceOf(IAPConfig.lifetimeId, '\$89.99');

    String perWeek(String yearlyPriceString) {
      final p = ref.read(proProvider.notifier).packageFor(IAPConfig.yearlyId);
      final price = p?.storeProduct.price ?? 39.99;
      // Without store data, reuse the currency symbol from the fallback
      // price string so the equivalent reads "\$0.77 per week".
      final symbol = p?.storeProduct.currencyCode ??
          yearlyPriceString.replaceAll(RegExp(r'[0-9.,]'), '');
      final weeklyEq = (price / 52).toStringAsFixed(2);
      return context
          .tr('perWeekEquiv', {'price': '$symbol$weeklyEq'.trim()});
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
                            child: Text(title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700)),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(badge,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ],
                      ),
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(note,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant)),
                        ),
                    ],
                  ),
                ),
                Text(price,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      );
    }

    final features = [
      (Icons.all_inclusive_rounded, context.tr('featureUnlimited')),
      (Icons.branding_watermark_outlined, context.tr('featureWatermark')),
      (Icons.block_rounded, context.tr('featureAds')),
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
                    child: Icon(Icons.workspace_premium_rounded,
                        size: 38, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.trigger == PaywallTrigger.freeLimit
                        ? context.tr('freeLimitTitle')
                        : context.tr('paywallTitle'),
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.trigger == PaywallTrigger.freeLimit
                        ? context.tr('freeLimitBody', {
                            'count': '${IAPConfig.freeMonthlyInvoiceLimit}'
                          })
                        : context.tr('paywallSubtitle'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ...features.map((f) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Icon(f.$1,
                                size: 22, color: theme.colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(f.$2,
                                    style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      )),
                  const SizedBox(height: 20),

                  // Yearly: default, highlighted, trial.
                  planCard(
                    id: IAPConfig.yearlyId,
                    title: context.tr('planYearly'),
                    price: yearly,
                    note:
                        '${perWeek(yearly)} · ${context.tr('trialLine', {
                          'days': '${IAPConfig.yearlyTrialDays}',
                          'price': yearly,
                        })}',
                    badge: context.tr('mostPopular'),
                  ),
                  planCard(
                    id: IAPConfig.monthlyId,
                    title: context.tr('planMonthly'),
                    price: monthly,
                  ),
                  if (!_showAllPlans)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _showAllPlans = true),
                        child: Text(context.tr('morePlans')),
                      ),
                    ),
                  if (_showAllPlans) ...[
                    planCard(
                      id: IAPConfig.weeklyId,
                      title: context.tr('planWeekly'),
                      price: weekly,
                    ),
                    planCard(
                      id: IAPConfig.lifetimeId,
                      title: context.tr('planLifetime'),
                      price: lifetime,
                      note: context.tr('oneTimePayment'),
                    ),
                  ],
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
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _busy ? null : _buy,
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(context.tr('paywallCta')),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('paywallLegal'),
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: _busy ? null : _restore,
                    child: Text(context.tr('paywallRestore')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.tr('purchaseFailed'))));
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            context.tr(ok ? 'restoreDone' : 'restoreNone'))));
    if (ok) Navigator.of(context).pop(true);
  }

  Future<void> _close(BuildContext context) async {
    // One-time welcome offer the first time the paywall is dismissed.
    final navigator = Navigator.of(context);
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('welcome_offer_seen') ?? false;
    if (!context.mounted) return;
    if (!seen) {
      await prefs.setBool('welcome_offer_seen', true);
      if (!context.mounted) return;
      final shown = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (_) => const _WelcomeOfferSheet(),
      );
      if (shown == true) {
        navigator.pop(true);
        return;
      }
    }
    navigator.pop(false);
  }
}

/// One-time welcome offer (~45% off yearly), shown once when the first
/// paywall is closed. No countdown, no pressure: a plain better price.
class _WelcomeOfferSheet extends ConsumerWidget {
  const _WelcomeOfferSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pkg = ref.read(proProvider.notifier).welcomePackage;
    final price = pkg?.storeProduct.priceString ?? '\$21.99';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_offer_rounded,
                size: 44, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(context.tr('welcomeTitle'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              context.tr('welcomeBody', {'price': price}),
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: pkg == null
                  ? () => Navigator.pop(context, false)
                  : () async {
                      try {
                        final ok =
                            await ref.read(proProvider.notifier).purchase(pkg);
                        if (context.mounted) Navigator.pop(context, ok);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content:
                                  Text(context.tr('purchaseFailed'))));
                          Navigator.pop(context, false);
                        }
                      }
                    },
              child: Text(context.tr('welcomeCta')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.tr('welcomeDecline')),
            ),
          ],
        ),
      ),
    );
  }
}
