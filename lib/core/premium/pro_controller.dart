import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';
import '../models/models.dart';

/// Pro entitlements, RevenueCat offerings and free-tier limits.
///
/// While [IAPConfig.paymentsEnabled] is false the controller never touches the
/// SDK: [isPro] reports true so the whole app stays unlocked, exactly as the
/// app shipped before monetization.
class ProState {
  const ProState({
    this.isPro = true,
    this.offerings,
    this.ready = false,
    this.purchasing = false,
  });

  final bool isPro;
  final Offerings? offerings;
  final bool ready;
  final bool purchasing;

  ProState copyWith({
    bool? isPro,
    Offerings? offerings,
    bool? ready,
    bool? purchasing,
  }) => ProState(
    isPro: isPro ?? this.isPro,
    offerings: offerings ?? this.offerings,
    ready: ready ?? this.ready,
    purchasing: purchasing ?? this.purchasing,
  );
}

final proProvider = NotifierProvider<ProController, ProState>(
  ProController.new,
);

class ProController extends Notifier<ProState> {
  @override
  ProState build() {
    if (!IAPConfig.paymentsEnabled) return const ProState(isPro: true);
    _init();
    return const ProState(isPro: false);
  }

  Future<void> _init() async {
    try {
      final key = defaultTargetPlatform == TargetPlatform.iOS
          ? IAPConfig.revenueCatIosKey
          : IAPConfig.revenueCatAndroidKey;
      if (key.isEmpty) return;
      await Purchases.configure(PurchasesConfiguration(key));
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfo);
      final info = await Purchases.getCustomerInfo();
      final offerings = await Purchases.getOfferings();
      state = state.copyWith(
        isPro: _hasPro(info),
        offerings: offerings,
        ready: true,
      );
    } catch (e) {
      debugPrint('Pro init failed: $e');
    }
  }

  void _onCustomerInfo(CustomerInfo info) {
    state = state.copyWith(isPro: _hasPro(info));
  }

  bool _hasPro(CustomerInfo info) =>
      info.entitlements.all[IAPConfig.entitlement]?.isActive ?? false;

  /// The main offering's packages, or null when offerings aren't loaded.
  List<Package>? get packages {
    final offerings = state.offerings;
    if (offerings == null) return null;
    for (final id in IAPConfig.offeringIds) {
      final o = offerings.all[id];
      if (o != null) return o.availablePackages;
    }
    return offerings.current?.availablePackages;
  }

  Package? packageFor(String productId) {
    final list = packages ?? const <Package>[];
    for (final p in list) {
      final id = p.storeProduct.identifier;
      // Play subscriptions come back as "<product>:<basePlan>".
      if (id == productId || id.startsWith('$productId:')) return p;
    }
    // Fall back to the standard RevenueCat package slots.
    final type = productId == IAPConfig.yearlyId
        ? PackageType.annual
        : productId == IAPConfig.monthlyId
        ? PackageType.monthly
        : null;
    if (type != null) {
      for (final p in list) {
        if (p.packageType == type) return p;
      }
    }
    return null;
  }

  /// The discounted welcome-offer package, when the store exposes it.
  /// The catalog keeps it in the separate "welcome" offering.
  Package? get welcomePackage {
    final offering = state.offerings?.all[IAPConfig.welcomeOfferingId];
    for (final p in offering?.availablePackages ?? const <Package>[]) {
      if (p.storeProduct.identifier == IAPConfig.welcomeYearlyId) return p;
    }
    return null;
  }

  Future<bool> purchase(Package package) async {
    if (state.purchasing) return false;
    state = state.copyWith(purchasing: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      final pro = _hasPro(result.customerInfo);
      state = state.copyWith(isPro: pro, purchasing: false);
      if (pro) {
        await _markTrialReminderIfNeeded(package);
      }
      return pro;
    } catch (e) {
      state = state.copyWith(purchasing: false);
      debugPrint('Purchase failed: $e');
      rethrow;
    }
  }

  /// True when at least one entitlement came back active after restore.
  Future<bool> restore() async {
    try {
      final info = await Purchases.restorePurchases();
      final pro = _hasPro(info);
      state = state.copyWith(isPro: pro);
      return pro;
    } catch (e) {
      debugPrint('Restore failed: $e');
      return false;
    }
  }

  /// Schedules the trial reminder promised on the paywall when a yearly
  /// package carrying a free trial is purchased. Trial length comes from
  /// the store product's free introductory offer, never a constant.
  Future<void> _markTrialReminderIfNeeded(Package package) async {
    if (package.storeProduct.identifier != IAPConfig.yearlyId) return;
    final days = _freeIntroDays(package);
    if (days == null) return; // no free trial on the store product
    try {
      final prefs = await SharedPreferences.getInstance();
      final trialEnd = DateTime.now()
          .add(Duration(days: days))
          .millisecondsSinceEpoch;
      await prefs.setInt('pro_trial_end', trialEnd);
      // The reminder notification itself is scheduled by ReminderService,
      // which reads this marker on the next app start.
    } catch (e) {
      debugPrint('Trial marker failed: $e');
    }
  }

  /// Days in the store product's free introductory period, or null when
  /// the product has no free trial. Mirrors the paywall's trial line.
  int? _freeIntroDays(Package package) {
    final intro = package.storeProduct.introductoryPrice;
    if (intro == null || intro.price > 0) return null;
    final n = intro.periodNumberOfUnits * intro.cycles;
    return switch (intro.periodUnit) {
      PeriodUnit.day => n,
      PeriodUnit.week => n * 7,
      PeriodUnit.month => n * 30,
      PeriodUnit.year => n * 365,
      PeriodUnit.unknown => null,
    };
  }
}

/// Invoices created in the current calendar month (free-tier meter).
int invoicesThisMonth(List<InvoiceDocument> docs) {
  final now = DateTime.now();
  final prefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  return docs
      .where((d) => d.type == DocType.invoice && d.issueDate.startsWith(prefix))
      .length;
}

/// Whether creating one more invoice stays inside the free tier.
/// [bonus] is the extra invoices earned by watching rewarded ads.
bool canCreateInvoice(bool isPro, List<InvoiceDocument> docs, {int bonus = 0}) {
  if (!IAPConfig.paymentsEnabled) return true;
  if (isPro) return true;
  return invoicesThisMonth(docs) <
      IAPConfig.freeMonthlyInvoiceLimit + bonus;
}

/// Extra free invoices earned this month by watching rewarded ads.
/// Persisted per calendar month; the entry point is on Home, visible
/// before the free limit is reached (owner rule).
int rewardedBonusInvoices = 0;

String _bonusMonthKey() {
  final now = DateTime.now();
  return 'rewarded_bonus_${now.year}_${now.month}';
}

Future<void> loadRewardedBonus() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    rewardedBonusInvoices = prefs.getInt(_bonusMonthKey()) ?? 0;
  } catch (_) {}
}

Future<void> grantRewardedBonus() async {
  rewardedBonusInvoices++;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bonusMonthKey(), rewardedBonusInvoices);
  } catch (_) {}
}

/// PDF watermark rule: free users get one, Pro doesn't.
/// Set when the user watched a rewarded ad for one watermark-free export.
/// Cleared when they leave the document screen.
bool rewardedWatermarkFree = false;

bool pdfHasWatermark(bool isPro) {
  if (!IAPConfig.paymentsEnabled) return false;
  if (rewardedWatermarkFree) return false;
  return !isPro;
}

/// Last known Pro state from the previous run, loaded before the app starts.
/// Used only to keep ads off for paying users while the store is loading.
bool proCachedAtLaunch = false;

/// True when no ad of any kind may load or show: the user is Pro, or the
/// store has not answered yet and the last known state was Pro.
bool adsSuppressedFor(ProState s) =>
    s.isPro || (!s.ready && proCachedAtLaunch);
