import 'package:flutter/foundation.dart';

/// AdMob configuration.
///
/// Real AdMob IDs in release builds. Google's official test IDs only in proof
/// builds (--dart-define=ADMOB_PROOF=true), which a release build compiles out:
/// clicking live ads in development violates AdMob policy, and a test unit
/// served to a real user is a policy problem too, so the default for any other
/// build is no ads.
///
/// All five formats are shown: banner above the bottom bar, interstitial
/// at natural breaks, app-open on return from background, native in the
/// documents list (own MediaView factory, labelled Ad), rewarded entry on
/// Home before the free limit. Pro removes all.
class AdConfig {
  static bool get adsEnabled => isConfigured;

  /// Proof builds may use Google's public test units so a device can prove the
  /// ad path end to end. The flag is a compile-time constant ANDed with
  /// kReleaseMode, also a compile-time constant, so a release build cannot take
  /// this path: it is compiled out, not left unused. Without the flag a
  /// non-release build shows no ads at all, which is the safe default: a test
  /// unit served to a real user is a policy problem, and an empty unit is not.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  // -- App IDs (also declared in AndroidManifest.xml / Info.plist) ----------
  static const String admobAppIdAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177~9291134176'
      : (proofMode ? 'ca-app-pub-3940256099942544~3347511713' : '');
  static const String admobAppIdIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177~9015136075'
      : (proofMode ? 'ca-app-pub-3940256099942544~1458002511' : '');

  // -- Banner ---------------------------------------------------------------
  static const String bannerAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/6664970836'
      : (proofMode ? 'ca-app-pub-3940256099942544/6300978111' : '');
  static const String bannerIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/8068885916'
      : (proofMode ? 'ca-app-pub-3940256099942544/2934735716' : '');

  // -- Interstitial -----------------------------------------------------------
  static const String interstitialAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/1633357191'
      : (proofMode ? 'ca-app-pub-3940256099942544/1033173712' : '');
  static const String interstitialIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/9851240445'
      : (proofMode ? 'ca-app-pub-3940256099942544/4411468910' : '');

  // -- Rewarded ---------------------------------------------------------------
  static const String rewardedAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/3677387405'
      : (proofMode ? 'ca-app-pub-3940256099942544/5224354917' : '');
  static const String rewardedIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/6614135763'
      : (proofMode ? 'ca-app-pub-3940256099942544/1712485313' : '');

  // -- App open -----------------------------------------------------------------
  static const String appOpenAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/5166563049'
      : (proofMode ? 'ca-app-pub-3940256099942544/9257395921' : '');
  static const String appOpenIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/2001137489'
      : (proofMode ? 'ca-app-pub-3940256099942544/5575463023' : '');
  // -- Native (documents list, own listTile factory) -------------------------
  static const String nativeAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/2202981641'
      : (proofMode ? 'ca-app-pub-3940256099942544/2247696110' : '');
  static const String nativeIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/9635618026'
      : (proofMode ? 'ca-app-pub-3940256099942544/3986624511' : '');

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';
  /// True only when a real unit id is configured for this build. There is no
  /// test-id fallback: without a real unit the app shows no ads at all.
  static bool get isConfigured => bannerAndroid.isNotEmpty || bannerIos.isNotEmpty;

}
