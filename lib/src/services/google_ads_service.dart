import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class GoogleAdsService {
  int _lastShowInterstitialAds = 0;
  int _lastShowAppOpenAds = 0;
  int _lastShowRewardedAds = 0;
  late final AdRequest _requestGoogleAds;
  GoogleAdsService({
    required String interstitialAdUnitIdAndroid,
    required String interstitialAdUnitIdIOS,
    required String bannerAdUnitIdAndroid,
    required String bannerAdUnitIdIOS,
    required String appOpenAdsUnitIdAndroid,
    required String appOpenAdsUnitIdIOS,
    required String rewardedAdUnitIdAndroid,
    required String rewardedAdUnitIdIOS,
    required List<String> requestGoogleAdsKeywords,
  }) {
    MobileAds.instance.initialize();

    _requestGoogleAds = AdRequest(
      keywords: requestGoogleAdsKeywords,
      nonPersonalizedAds: false,
    );
    _appOpenAdUnitId =
        Platform.isAndroid ? appOpenAdsUnitIdAndroid : appOpenAdsUnitIdIOS;

    _interstitialAdUnitId = Platform.isAndroid
        ? interstitialAdUnitIdAndroid
        : interstitialAdUnitIdIOS;
    _rewardedAdUnitId =
        Platform.isAndroid ? rewardedAdUnitIdAndroid : rewardedAdUnitIdIOS;

    _bannerAdUnitIdAdUnitId =
        Platform.isAndroid ? bannerAdUnitIdAndroid : bannerAdUnitIdIOS;
    _loadAppOpenAd();
    _loadInterstitialAd();
    _loadRewardedAd();
    _loadBannerAd();
  }

  //============================
  // App Open ads
  //============================
  late final String _appOpenAdUnitId;
  AppOpenAd? _appOpenAd;

  /// Loads an app open ads.
  void _loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: _appOpenAdUnitId,
      request: _requestGoogleAds,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdFailedToLoad: (error) {
          debugPrint('AppOpenAd failed to load: $error');
        },
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            // Called when the ad showed the full screen content.
            onAdShowedFullScreenContent: (ad) {},
            // Called when an impression occurs on the ad.
            onAdImpression: (ad) {},
            // Called when the ad failed to show full screen content.
            onAdFailedToShowFullScreenContent: (ad, err) {
              // Dispose the ad here to free resources.
              ad.dispose();
            },
            // Called when the ad dismissed full screen content.
            onAdDismissedFullScreenContent: (ad) {
              // Dispose the ad here to free resources.
              ad.dispose();
              _loadAppOpenAd();
            },
            // Called when a click is recorded for an ad.
            onAdClicked: (ad) {},
          );
          _appOpenAd = ad;
        },
      ),
    );
  }

  void loadAppOpenAds({VoidCallback? beforeStart, int gapInSecond = 0}) {
    if (DateTime.now().millisecondsSinceEpoch - _lastShowAppOpenAds >
        (gapInSecond * 1000)) {
      if (beforeStart != null) {
        beforeStart();
      }
      _appOpenAd?.show();
      _lastShowAppOpenAds = DateTime.now().millisecondsSinceEpoch;
    }
  }

  //============================
  // Interstitial ads
  //============================

  InterstitialAd? _interstitialAd;
  late final String _interstitialAdUnitId;

  /// Loads an interstitial ads.
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: _requestGoogleAds,
      adLoadCallback: InterstitialAdLoadCallback(
        // Called when an ad is successfully received.
        onAdLoaded: (ad) {
          debugPrint('$ad loaded.');
          ad.fullScreenContentCallback = FullScreenContentCallback(
            // Called when the ad showed the full screen content.
            onAdShowedFullScreenContent: (ad) {},
            // Called when an impression occurs on the ad.
            onAdImpression: (ad) {},
            // Called when the ad failed to show full screen content.
            onAdFailedToShowFullScreenContent: (ad, err) {
              // Dispose the ad here to free resources.
              ad.dispose();
            },
            // Called when the ad dismissed full screen content.
            onAdDismissedFullScreenContent: (ad) {
              // Dispose the ad here to free resources.
              ad.dispose();
              _loadInterstitialAd();
            },
            // Called when a click is recorded for an ad.
            onAdClicked: (ad) {},
          );
          // Keep a reference to the ad so you can show it later.
          _interstitialAd = ad;
        },
        // Called when an ad request failed.
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('InterstitialAd failed to load: $error');
        },
      ),
    );
  }

  /// Returns a handle for the loaded interstitial ad, or `null` when no ad is
  /// currently loaded.
  InterstitialAdHandle? _createInterstitialHandle() {
    final ad = _interstitialAd;
    if (ad == null) {
      return null;
    }
    return _GoogleInterstitialAdHandle(ad);
  }

  void loadInterstitialAds({
    VoidCallback? beforeStart,
    VoidCallback? afterEnd,
    int gapInSecond = 0,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastShowInterstitialAds <= (gapInSecond * 1000)) {
      return;
    }
    _lastShowInterstitialAds = now;

    InterstitialAdRequestRunner.runRequest(
      handle: _createInterstitialHandle(),
      onStart: beforeStart,
      onEnd: afterEnd,
      onReload: _loadInterstitialAd,
    );
  }

  //============================
  // Rewarded ads
  //============================

  RewardedAd? _rewardedAd;
  late final String _rewardedAdUnitId;

  /// Loads an rewarded ads.
  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: _requestGoogleAds,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        // Called when an ad is successfully received.
        onAdLoaded: (ad) {
          debugPrint('$ad loaded.');
          ad.fullScreenContentCallback = FullScreenContentCallback(
            // Called when the ad showed the full screen content.
            onAdShowedFullScreenContent: (ad) {},
            // Called when an impression occurs on the ad.
            onAdImpression: (ad) {},
            // Called when the ad failed to show full screen content.
            onAdFailedToShowFullScreenContent: (ad, err) {
              // Dispose the ad here to free resources.
              ad.dispose();
            },
            // Called when the ad dismissed full screen content.
            onAdDismissedFullScreenContent: (ad) {
              // Dispose the ad here to free resources.
              ad.dispose();
              _loadRewardedAd();
            },
            // Called when a click is recorded for an ad.
            onAdClicked: (ad) {},
          );
          // Keep a reference to the ad so you can show it later.
          _rewardedAd = ad;
        },
        // Called when an ad request failed.
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('RewardedAd failed to load: $error');
        },
      ),
    );
  }

  void loadRewardedAds({
    VoidCallback? beforeStart,
    int gapInSecond = 0,
    VoidCallback? onUserEarnedReward,
  }) {
    if (DateTime.now().millisecondsSinceEpoch - _lastShowRewardedAds >
        (gapInSecond * 1000)) {
      if (beforeStart != null) {
        beforeStart();
      }
      _rewardedAd?.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          if (onUserEarnedReward != null) {
            onUserEarnedReward();
          }
        },
      );
      _lastShowRewardedAds = DateTime.now().millisecondsSinceEpoch;
    }
  }

  //============================
  // banner ads
  //============================

  BannerAd? _bannerAd;
  late final String _bannerAdUnitIdAdUnitId;

  /// Loads a banner ad.
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitIdAdUnitId,
      request: _requestGoogleAds,
      size: AdSize.fullBanner,
      listener: BannerAdListener(
        // Called when an ad is successfully received.
        onAdLoaded: (ad) {
          debugPrint('$ad loaded.');
          // _isLoaded = true;
        },
        // Called when an ad request failed.
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          // Dispose the ad here to free resources.
          ad.dispose();
          _bannerAd = null;
        },
        onAdOpened: (Ad ad) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        },
        // Called when an ad removes an overlay that covers the screen.
        onAdClosed: (Ad ad) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        },
        // Called when an impression occurs on the ad.
        onAdImpression: (Ad ad) {},
      ),
    )..load();
  }

  BannerAd? get bannerAd => _bannerAd;
}

/// Minimal seam over a loaded interstitial ad so the request/start/end pairing
/// contract can be tested without the Google Mobile Ads SDK.
abstract class InterstitialAdHandle {
  /// Shows the loaded ad.
  Future<void> show();

  /// Frees the underlying ad resources.
  void dispose();

  /// Invoked when the ad is dismissed.
  set onDismissed(VoidCallback? callback);

  /// Invoked when the ad fails to show.
  set onFailedToShow(void Function(Object error)? callback);
}

/// Adapts the real interstitial ad to [InterstitialAdHandle].
class _GoogleInterstitialAdHandle implements InterstitialAdHandle {
  _GoogleInterstitialAdHandle(this._ad) {
    _ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {},
      onAdImpression: (ad) {},
      onAdFailedToShowFullScreenContent: (ad, err) =>
          _onFailedToShow?.call(err),
      onAdDismissedFullScreenContent: (ad) => _onDismissed?.call(),
      onAdClicked: (ad) {},
    );
  }

  final InterstitialAd _ad;
  VoidCallback? _onDismissed;
  void Function(Object error)? _onFailedToShow;

  @override
  Future<void> show() => _ad.show();

  @override
  void dispose() => _ad.dispose();

  @override
  set onDismissed(VoidCallback? callback) => _onDismissed = callback;

  @override
  set onFailedToShow(void Function(Object error)? callback) =>
      _onFailedToShow = callback;
}

/// Runs one interstitial request, guaranteeing the start/end callbacks pair
/// exactly once for every request that actually starts.
abstract final class InterstitialAdRequestRunner {
  static void runRequest({
    required InterstitialAdHandle? handle,
    VoidCallback? onStart,
    VoidCallback? onEnd,
    VoidCallback? onReload,
  }) {
    if (handle == null) {
      return;
    }

    VoidCallback? pendingEnd = onEnd;
    void release() {
      final callback = pendingEnd;
      pendingEnd = null;
      callback?.call();
    }

    handle.onDismissed = () {
      handle.dispose();
      release();
      onReload?.call();
    };
    handle.onFailedToShow = (Object _) {
      handle.dispose();
      release();
    };

    onStart?.call();

    Future.sync(handle.show).catchError((Object _) {
      handle.dispose();
      release();
    });
  }
}
