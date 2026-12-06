import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../premium/pro_controller.dart';
import 'ads_controller.dart';

/// Anchored banner for the free plan. Renders nothing for Pro users, before
/// consent allows ads, or when the ad fails to load.
class BannerAdBar extends ConsumerStatefulWidget {
  const BannerAdBar({super.key});

  @override
  ConsumerState<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends ConsumerState<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _attempts = 0;
  Timer? _retry;

  // 30 s, 60 s, then every 5 min, five retries at most.
  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];

  @override
  void initState() {
    super.initState();
    AdsController.instance.ready.addListener(_maybeLoad);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoad());
  }

  void _maybeLoad() {
    if (!mounted || _requested || kIsWeb) return;
    if (!AdConfig.adsEnabled || !AdsController.instance.ready.value) return;
    if (adsSuppressedFor(ref.read(proProvider))) return;
    _requested = true;
    final id = defaultTargetPlatform == TargetPlatform.iOS
        ? AdConfig.bannerIos
        : AdConfig.bannerAndroid;
    _ad = BannerAd(
      adUnitId: id,
      size: AdSize.banner,
      request: AdsController.instance.adRequest,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
          if (_attempts < _backoff.length) {
            _retry?.cancel();
            _retry = Timer(_backoff[_attempts++], () {
              _requested = false;
              _maybeLoad();
            });
          }
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    AdsController.instance.ready.removeListener(_maybeLoad);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pro = adsSuppressedFor(ref.watch(proProvider));
    final ad = _ad;
    if (pro || !_loaded || ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
