import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import 'fullscreen_ads.dart';

/// AdMob lifecycle: UMP consent first, then ads only while the user is not
/// Pro. Everything is dormant while [AdConfig.adsEnabled] is false.
class AdsController {
  AdsController._();
  static final AdsController instance = AdsController._();

  /// True once consent allowed ads and the SDK is initialised.
  final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  bool _initialized = false;
  bool _consentReady = false;
  bool _isPro = false;

  /// iOS App Tracking Transparency result: true when the user declined or
  /// is restricted, so every ad request goes out non-personalized.
  bool _trackingDenied = false;

  /// Ad request used by every format: non-personalized when tracking is
  /// denied on iOS.
  AdRequest get adRequest => AdRequest(nonPersonalizedAds: _trackingDenied);

  Future<void> _requestTrackingAuthorization() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      var s = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (s == TrackingStatus.notDetermined) {
        // The system ignores the prompt if the app is not active yet.
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        s = await AppTrackingTransparency.requestTrackingAuthorization();
      }
      _trackingDenied =
          s == TrackingStatus.denied || s == TrackingStatus.restricted;
    } catch (e) {
      debugPrint('ATT: $e');
      _trackingDenied = true;
    }
  }

  /// Call once at startup AND again whenever Pro status flips. Ads only ever
  /// initialize for non-Pro users, and only after the UMP consent flow has
  /// run (EEA users get the consent form, everyone else is marked through).
  Future<void> ensureStarted({required bool isPro}) async {
    _isPro = isPro;
    if (!AdConfig.adsEnabled) return;
    if (isPro) return;
    if (_initialized) return;
    try {
      await _gatherConsent();
      if (!_consentReady) return;
      await _requestTrackingAuthorization();
      await MobileAds.instance.initialize();
      _initialized = true;
      ready.value = true;
      FullScreenAds.instance.start(
        interstitialId: defaultTargetPlatform == TargetPlatform.iOS
            ? AdConfig.interstitialIos
            : AdConfig.interstitialAndroid,
        appOpenId: defaultTargetPlatform == TargetPlatform.iOS
            ? AdConfig.appOpenIos
            : AdConfig.appOpenAndroid,
        rewardedId: defaultTargetPlatform == TargetPlatform.iOS
            ? AdConfig.rewardedIos
            : AdConfig.rewardedAndroid,
        isPro: () => _isPro,
      );
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }

  Future<void> _gatherConsent() async {
    final info = ConsentInformation.instance;
    try {
      final updated = Completer<bool>();
      info.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          if (await info.isConsentFormAvailable()) {
            final shown = Completer<void>();
            ConsentForm.loadAndShowConsentFormIfRequired((error) {
              if (error != null) {
                debugPrint('UMP form error: ${error.message}');
              }
              shown.complete();
            });
            await shown.future;
          }
          updated.complete(await info.canRequestAds());
        },
        (error) async {
          debugPrint(
            'UMP update failed (${error.errorCode}): ${error.message}',
          );
          // A failed consent refresh must not silently kill ads: earlier
          // consent state may already allow requests.
          try {
            updated.complete(await info.canRequestAds());
          } catch (_) {
            updated.complete(false);
          }
        },
      );
      _consentReady = await updated.future;
    } catch (e) {
      debugPrint('UMP consent failed: $e');
      try {
        _consentReady = await info.canRequestAds();
      } catch (_) {
        _consentReady = false;
      }
    }
  }
}
