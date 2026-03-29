// Purpose: Owns the Home screen banner ad widget lifecycle and keeps ad disposal safe.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../providers/app_providers.dart';
import 'app_card.dart';

class HomeBannerAd extends ConsumerStatefulWidget {
  const HomeBannerAd({super.key});

  @override
  ConsumerState<HomeBannerAd> createState() => _HomeBannerAdState();
}

class _HomeBannerAdState extends ConsumerState<HomeBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();

    // Banner ads are initialized here so this widget controls its own native
    // resources and can dispose the ad as soon as the screen is destroyed.
    _bannerAd = ref
        .read(adMobServiceProvider)
        .createHomeBannerAd(
          onLoaded: () {
            if (mounted) {
              setState(() => _isLoaded = true);
            }
          },
          onFailed: (LoadAdError error) {
            if (mounted) {
              setState(() => _isLoaded = false);
            }
          },
        );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    // The banner is shown only after a successful load callback.
    // Swap the test unit ID in AdMobService with your production ID before release.
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SizedBox(
        height: _bannerAd!.size.height.toDouble(),
        width: _bannerAd!.size.width.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
