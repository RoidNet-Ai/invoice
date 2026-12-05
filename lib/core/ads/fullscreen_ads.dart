import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// App-open and interstitial ads with load retry and show guards.
///
/// Guards: nothing within the first minute after launch, at least three
/// minutes between interstitials, and no full-screen ad right after another
/// one was dismissed. Pro users never load or see any. Load failures are
/// logged (debug only) and retried at 30 s, 60 s, then every 5 min, five
/// retries at most.
class FullScreenAds with WidgetsBindingObserver {
  FullScreenAds._();
  static final FullScreenAds instance = FullScreenAds._();

  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];
  static const _launchQuiet = Duration(minutes: 1);
  static const _interstitialGap = Duration(minutes: 3);
  static const _afterAnyAd = Duration(minutes: 1);
  static const _resumeAfter = Duration(seconds: 30);
  static const _appOpenMaxAge = Duration(hours: 4);

  final DateTime _launch = DateTime.now();
  String _interstitialId = '';
  String _appOpenId = '';
  bool Function() _isPro = () => false;
  bool _started = false;

  InterstitialAd? _interstitial;
  AppOpenAd? _appOpen;
  DateTime? _appOpenLoadedAt;
  bool _loadingInterstitial = false;
  bool _loadingAppOpen = false;
  int _interstitialTries = 0;
  int _appOpenTries = 0;
  Timer? _interstitialTimer;
  Timer? _appOpenTimer;
  bool _showing = false;
  DateTime? _lastAdEnd;
  DateTime? _lastInterstitial;
  DateTime? _pausedAt;

  /// Call once the ads SDK is initialised (consent allowed requests).
  void start({
    required String interstitialId,
    required String appOpenId,
    required bool Function() isPro,
  }) {
    if (kIsWeb || _started) return;
    _started = true;
    _interstitialId = interstitialId;
    _appOpenId = appOpenId;
    _isPro = isPro;
    WidgetsBinding.instance.addObserver(this);
    _loadInterstitial();
    _loadAppOpen();
  }

  bool get _blocked =>
      !_started ||
      _isPro() ||
      _showing ||
      DateTime.now().difference(_launch) < _launchQuiet ||
      (_lastAdEnd != null &&
          DateTime.now().difference(_lastAdEnd!) < _afterAnyAd);

  void _loadInterstitial() {
    if (_isPro() || _loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialTries = 0;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('Interstitial failed (${error.code}): ${error.message}');
          if (_interstitialTries < _backoff.length) {
            _interstitialTimer?.cancel();
            _interstitialTimer = Timer(
              _backoff[_interstitialTries++],
              _loadInterstitial,
            );
          }
        },
      ),
    );
  }

  void _loadAppOpen() {
    if (_isPro() || _loadingAppOpen || _appOpen != null) return;
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: _appOpenId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingAppOpen = false;
          _appOpenTries = 0;
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          _loadingAppOpen = false;
          debugPrint('App open failed (${error.code}): ${error.message}');
          if (_appOpenTries < _backoff.length) {
            _appOpenTimer?.cancel();
            _appOpenTimer = Timer(_backoff[_appOpenTries++], _loadAppOpen);
          }
        },
      ),
    );
  }

  /// Show an interstitial at a natural break (after finishing a task).
  /// Silently does nothing when a guard blocks it or no ad is ready.
  void maybeShowInterstitial() {
    if (_blocked) return;
    final last = _lastInterstitial;
    if (last != null && DateTime.now().difference(last) < _interstitialGap) {
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showing = false;
        _lastAdEnd = DateTime.now();
        _lastInterstitial = _lastAdEnd;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint(
          'Interstitial show failed (${error.code}): ${error.message}',
        );
        ad.dispose();
        _showing = false;
        _loadInterstitial();
      },
    );
    ad.show();
  }

  void _maybeShowAppOpen() {
    if (_blocked) return;
    final ad = _appOpen;
    final at = _appOpenLoadedAt;
    if (ad == null || at == null) {
      _loadAppOpen();
      return;
    }
    if (DateTime.now().difference(at) > _appOpenMaxAge) {
      ad.dispose();
      _appOpen = null;
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showing = false;
        _lastAdEnd = DateTime.now();
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('App open show failed (${error.code}): ${error.message}');
        ad.dispose();
        _showing = false;
        _loadAppOpen();
      },
    );
    ad.show();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final p = _pausedAt;
      _pausedAt = null;
      // Returning from an ad or a system dialog is not a real app return.
      if (p != null && DateTime.now().difference(p) >= _resumeAfter) {
        _maybeShowAppOpen();
      }
    }
  }
}
