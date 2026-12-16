import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ads_controller.dart';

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
  String _rewardedId = '';
  bool Function() _isPro = () => false;
  bool _started = false;

  RewardedAd? _rewarded;
  bool _loadingRewarded = false;
  int _rewardedTries = 0;
  Timer? _rewardedTimer;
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
    String rewardedId = '',
    required bool Function() isPro,
  }) {
    if (kIsWeb || _started) return;
    _started = true;
    _interstitialId = interstitialId;
    _appOpenId = appOpenId;
    _rewardedId = rewardedId;
    _isPro = isPro;
    WidgetsBinding.instance.addObserver(this);
    _loadInterstitial();
    _loadAppOpen();
    _loadRewarded();
  }

  bool get _blocked =>
      !_started ||
      _isPro() ||
      _showing ||
      DateTime.now().difference(_launch) < _launchQuiet ||
      (_lastAdEnd != null &&
          DateTime.now().difference(_lastAdEnd!) < _afterAnyAd);

  void _loadInterstitial() {
    if (_interstitialId.isEmpty ||
        _isPro() ||
        _loadingInterstitial ||
        _interstitial != null) {
      return;
    }
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: AdsController.instance.adRequest,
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
    if (_appOpenId.isEmpty || _isPro() || _loadingAppOpen || _appOpen != null) {
      return;
    }
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: _appOpenId,
      request: AdsController.instance.adRequest,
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

  /// True when a rewarded ad is loaded and can be offered right now.
  bool get rewardedReady => _rewarded != null && !_isPro() && !_showing;

  void _loadRewarded() {
    if (_rewardedId.isEmpty ||
        _isPro() ||
        _loadingRewarded ||
        _rewarded != null) {
      return;
    }
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: AdsController.instance.adRequest,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewardedTries = 0;
          _rewarded = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingRewarded = false;
          debugPrint('Rewarded failed (${error.code}): ${error.message}');
          if (_rewardedTries < _backoff.length) {
            _rewardedTimer?.cancel();
            _rewardedTimer = Timer(_backoff[_rewardedTries++], _loadRewarded);
          }
        },
      ),
    );
  }

  /// Show a rewarded ad. Completes true only when the user earned the
  /// reward. Always ask the user first; never call this unprompted.
  Future<bool> showRewarded() {
    final done = Completer<bool>();
    final ad = _rewarded;
    if (ad == null || _showing || _isPro()) {
      _loadRewarded();
      done.complete(false);
      return done.future;
    }
    _rewarded = null;
    _showing = true;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showing = false;
        _lastAdEnd = DateTime.now();
        _loadRewarded();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded show failed (${error.code}): ${error.message}');
        ad.dispose();
        _showing = false;
        _loadRewarded();
        if (!done.isCompleted) done.complete(false);
      },
    );
    ad.show(onUserEarnedReward: (ad, reward) => earned = true);
    return done.future;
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
