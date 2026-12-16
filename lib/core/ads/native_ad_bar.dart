import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../premium/pro_controller.dart';
import 'ads_controller.dart';

/// Native ad for lists, rendered by the app's own platform factory
/// ("listTile": MediaView main asset + visible Ad badge). Collapses to
/// nothing while loading, on no-fill, and for Pro users.
class NativeAdBar extends ConsumerStatefulWidget {
  const NativeAdBar({super.key});

  @override
  ConsumerState<NativeAdBar> createState() => _NativeAdBarState();
}

class _NativeAdBarState extends ConsumerState<NativeAdBar> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  Timer? _retry;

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
        ? AdConfig.nativeIos
        : AdConfig.nativeAndroid;
    _ad = NativeAd(
      adUnitId: id,
      factoryId: 'listTile',
      request: AdsController.instance.adRequest,
      listener: NativeAdListener(
        onAdLoaded: (_) {
          debugPrint('Native ad loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Native failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
          _retry?.cancel();
          _retry = Timer(const Duration(seconds: 60), () {
            _requested = false;
            _maybeLoad();
          });
        },
        onAdImpression: (_) => debugPrint('Native ad shown'),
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
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: AdWidget(ad: ad),
    );
  }
}
