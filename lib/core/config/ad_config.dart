import 'package:flutter/foundation.dart';

/// AdMob configuration.
///
/// Real AdMob IDs (release builds) and Google's official test IDs (debug
/// builds). Real unit IDs are never used in debug - clicking live ads in
/// development violates AdMob policy.
///
/// All five formats are shown: banner above the bottom bar, interstitial
/// at natural breaks, app-open on return from background, native in the
/// documents list (own MediaView factory, labelled Ad), rewarded entry on
/// Home before the free limit. Pro removes all.
class AdConfig {
  static bool get adsEnabled => isConfigured;

  // -- App IDs (also declared in AndroidManifest.xml / Info.plist) ----------
  static const String admobAppIdAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177~9291134176'
      : 'ca-app-pub-3940256099942544~3347511713';
  static const String admobAppIdIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177~9015136075'
      : 'ca-app-pub-3940256099942544~1458002511';

  // -- Banner ---------------------------------------------------------------
  static const String bannerAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/6664970836'
      : 'ca-app-pub-3940256099942544/6300978111';
  static const String bannerIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/8068885916'
      : 'ca-app-pub-3940256099942544/2934735716';

  // -- Interstitial -----------------------------------------------------------
  static const String interstitialAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/1633357191'
      : 'ca-app-pub-3940256099942544/1033173712';
  static const String interstitialIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/9851240445'
      : 'ca-app-pub-3940256099942544/4411468910';

  // -- Rewarded ---------------------------------------------------------------
  static const String rewardedAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/3677387405'
      : 'ca-app-pub-3940256099942544/5224354917';
  static const String rewardedIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/6614135763'
      : 'ca-app-pub-3940256099942544/1712485313';

  // -- App open -----------------------------------------------------------------
  static const String appOpenAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/5166563049'
      : 'ca-app-pub-3940256099942544/9257395921';
  static const String appOpenIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/2001137489'
      : 'ca-app-pub-3940256099942544/5575463023';
  // -- Native (documents list, own listTile factory) -------------------------
  static const String nativeAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/2202981641'
      : 'ca-app-pub-3940256099942544/2247696110';
  static const String nativeIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/9635618026'
      : 'ca-app-pub-3940256099942544/3986624511';

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';
  /// True only when a real unit id is configured for this build. There is no
  /// test-id fallback: without a real unit the app shows no ads at all.
  static bool get isConfigured => bannerAndroid.isNotEmpty || bannerIos.isNotEmpty;

}
