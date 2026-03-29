// Purpose: Handles AdMob lifecycle in one place so ad logic stays reusable and controlled.
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobService {
  final Random _random = Random();
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isShowingInterstitial = false;
  int _statisticsVisitCount = 0;

  bool get _adsSupported =>
      !kIsWeb && defaultTargetPlatform != TargetPlatform.macOS;

  /// These are Google's official test ad unit IDs.
  /// Replace these strings with your production IDs before Play Store release.
  String get _bannerAdUnitId {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'ca-app-pub-3940256099942544/6300978111';
      case TargetPlatform.iOS:
        return 'ca-app-pub-3940256099942544/2934735716';
      default:
        return '';
    }
  }

  String get _interstitialAdUnitId {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'ca-app-pub-3940256099942544/1033173712';
      case TargetPlatform.iOS:
        return 'ca-app-pub-3940256099942544/4411468910';
      default:
        return '';
    }
  }

  String get _rewardedAdUnitId {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'ca-app-pub-3940256099942544/5224354917';
      case TargetPlatform.iOS:
        return 'ca-app-pub-3940256099942544/1712485313';
      default:
        return '';
    }
  }

  Future<void> initialize() async {
    if (!_adsSupported) {
      return;
    }

    // Ads SDK is initialized once when the app boots.
    // This is the safest place to prepare shared ad resources.
    await MobileAds.instance.initialize();

    // Preload ads early so user-triggered flows do not wait on network latency.
    loadInterstitialAd();
    loadRewardedAd();
  }

  BannerAd? createHomeBannerAd({
    required VoidCallback onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    if (!_adsSupported || _bannerAdUnitId.isEmpty) {
      return null;
    }

    final BannerAd ad = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) => onLoaded(),
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          onFailed(error);
        },
      ),
    );

    // The banner is loaded immediately after creation.
    // Production apps usually keep test IDs here until store review is complete.
    ad.load();
    return ad;
  }

  void loadInterstitialAd() {
    if (!_adsSupported ||
        _interstitialAd != null ||
        _interstitialAdUnitId.isEmpty) {
      return;
    }

    // Interstitials are loaded in advance and only shown later when the UX allows it.
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  void loadRewardedAd() {
    if (!_adsSupported || _rewardedAd != null || _rewardedAdUnitId.isEmpty) {
      return;
    }

    // Rewarded ad support is optional right now, but the app is ready for future use.
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  void registerTransactionSaved() {
    loadInterstitialAd();

    // We intentionally show the ad only on some successful saves.
    // This protects retention and avoids interrupting every transaction flow.
    final bool shouldShow = _random.nextDouble() > 0.65;
    if (shouldShow) {
      showInterstitialIfReady();
    }
  }

  void registerStatisticsVisited() {
    _statisticsVisitCount += 1;
    loadInterstitialAd();

    // Statistics screen is high intent, but we still wait for repeated visits
    // before showing an interstitial to avoid harming the premium feel.
    if (_statisticsVisitCount % 4 == 0) {
      showInterstitialIfReady();
    }
  }

  void showInterstitialIfReady() {
    if (_interstitialAd == null || _isShowingInterstitial) {
      return;
    }

    // The ad is shown only when already loaded.
    // If you move to production IDs, keep this show timing conservative.
    _isShowingInterstitial = true;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        ad.dispose();
        _interstitialAd = null;
        _isShowingInterstitial = false;
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        ad.dispose();
        _interstitialAd = null;
        _isShowingInterstitial = false;
        loadInterstitialAd();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }

  void showRewardedAd({required VoidCallback onEarnedReward}) {
    if (_rewardedAd == null) {
      loadRewardedAd();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        onEarnedReward();
      },
    );
    _rewardedAd = null;
  }

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
