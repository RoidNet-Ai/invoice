/// Pro monetization config (IAP plan v2, aligned to the owner's IAP catalog).
///
/// RevenueCat-backed. Products, entitlement "pro" and offerings (default,
/// welcome) already exist in the owner's RevenueCat project. The SDK is wired
/// but `paymentsEnabled` stays OFF until the owner flips it on. While it is
/// off, the app behaves exactly as before: everything is unlocked, no paywall,
/// no watermark, no free-tier limit.
///
/// Public SDK keys are injected at build time, never committed:
///   flutter build ... --dart-define=RC_ANDROID_KEY=... --dart-define=RC_IOS_KEY=...
/// CI reads them from repository secrets.
class IAPConfig {
  IAPConfig._();

  /// RevenueCat public SDK keys, from dart-define / CI secrets.
  static const String revenueCatAndroidKey = String.fromEnvironment(
    'RC_ANDROID_KEY',
  );
  static const String revenueCatIosKey = String.fromEnvironment('RC_IOS_KEY');

  /// The single entitlement every Pro product grants.
  static const String entitlement = 'pro';

  static const String _prefix = 'com.roidnet.invoice';

  /// Store product ids (catalog).
  static const String weeklyId = '$_prefix.pro_weekly'; // legacy, not shown
  static const String monthlyId = '$_prefix.premium_monthly';
  static const String yearlyId =
      '$_prefix.premium_yearly'; // default, 7-day trial offer
  static const String lifetimeId = '$_prefix.pro_lifetime'; // high anchor

  /// One-time welcome offer (first year 50% off), shown when the very first
  /// paywall view is closed without a purchase. Lives in the welcome offering.
  static const String welcomeYearlyId = '$_prefix.pro_yearly_welcome';

  static const Set<String> allProductIds = {
    weeklyId,
    monthlyId,
    yearlyId,
    lifetimeId,
    welcomeYearlyId,
  };

  /// RevenueCat offering identifiers looked up, in order, for the main
  /// paywall. The catalog's current offering is "default".
  static const List<String> offeringIds = ['default'];

  /// Offering holding the discounted welcome package.
  static const String welcomeOfferingId = 'welcome';

  /// Free tier: how many invoices a free user may create per calendar month.
  static const int freeMonthlyInvoiceLimit = 3;

  /// Yearly trial length, days (store product owns the real trial config).
  static const int yearlyTrialDays = 7;

  /// Until the owner flips this on, every feature is free.
  static const bool paymentsEnabled = true;
}
