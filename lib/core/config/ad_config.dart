import 'package:flutter/foundation.dart';

/// AdMob configuration.
///
/// Ads are intentionally NOT wired yet: no SDK, nothing renders. This file
/// only holds the real AdMob IDs (release builds) and Google's official test
/// IDs (debug builds), so flipping on the SDK later is a config change.
/// Real unit IDs are never used in debug - clicking live ads in development
/// violates AdMob policy.
///
/// Formats covered match the app's planned placements: banner, interstitial,
/// rewarded and app open. Native advanced is not used by the app.
class AdConfig {
  static const bool adsEnabled = true;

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
  // Declared from his AdMob file (6 Dec 2026). These formats are not
  // served by this app today; the IDs are recorded so nothing is lost.
  static const String nativeAndroid = kReleaseMode
      ? 'ca-app-pub-1953373847953177/2202981641'
      : 'ca-app-pub-3940256099942544/2247696110';
  static const String nativeIos = kReleaseMode
      ? 'ca-app-pub-1953373847953177/9635618026'
      : 'ca-app-pub-3940256099942544/3986624511';

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';
}
