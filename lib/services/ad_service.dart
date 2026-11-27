import 'dart:async';
import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Rewarded-ad helper used to unlock more chat messages.
///
/// The IDs below are Google's official TEST ids. Before releasing, replace
/// them (and the app ids in AndroidManifest.xml / Info.plist) with your own
/// from the AdMob console.
class AdService {
  static const _androidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const _iosRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  static String get _unitId =>
      Platform.isIOS ? _iosRewardedId : _androidRewardedId;

  static Future<void> init() => MobileAds.instance.initialize();

  /// Loads and shows a rewarded ad.
  /// Returns true only if the user earned the reward (watched the ad).
  static Future<bool> showRewardedAd() async {
    final RewardedAd ad;
    try {
      ad = await _load();
    } catch (_) {
      return false; // no ad available / offline
    }

    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
      },
    );

    bool earned = false;
    await ad.show(onUserEarnedReward: (_, __) => earned = true);
    await closed.future;
    return earned;
  }

  static Future<RewardedAd> _load() {
    final c = Completer<RewardedAd>();
    RewardedAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: c.complete,
        onAdFailedToLoad: (e) => c.completeError(e),
      ),
    );
    return c.future;
  }
}
