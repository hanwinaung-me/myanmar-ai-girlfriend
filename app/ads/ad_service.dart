import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  // Google's official Android TEST banner and rewarded ad unit IDs.
  static const String _bannerId = 'ca-app-pub-3940256099942544/9214589741';
  static const String _rewardedId = 'ca-app-pub-3940256099942544/5224354917';

  static Future<void> initialize() => MobileAds.instance.initialize();

  BannerAd createBanner({required void Function(Ad) onLoaded}) {
    final ad = BannerAd(
      adUnitId: _bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    );
    ad.load();
    return ad;
  }

  void showRewarded({required void Function() onReward}) {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.show(onUserEarnedReward: (_, __) => onReward());
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }
}
