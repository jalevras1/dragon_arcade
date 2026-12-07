import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Only explicit Android builds can request ads. Development uses Google test
/// inventory; production requires the owner's real ad unit and consent setup.
class RewardedAds {
  RewardedAds._();
  static final instance = RewardedAds._();
  static const _test = bool.fromEnvironment('DL_TEST_ADS');
  static const _unit = String.fromEnvironment('DL_REWARDED_AD_UNIT');
  static const _testUnit = 'ca-app-pub-3940256099942544/5224354917';
  bool _busy = false;
  bool _initialized = false;
  bool get enabled => !kIsWeb && defaultTargetPlatform == TargetPlatform.android &&
      (_test || _unit.isNotEmpty);

  Future<bool> _consent() async {
    final done = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((error) async {
        if (!done.isCompleted) {
          try {
            done.complete(await ConsentInformation.instance.canRequestAds());
          } catch (_) { if (!done.isCompleted) done.complete(false); }
        }
      }),
      (_) { if (!done.isCompleted) done.complete(false); },
    );
    return done.future.timeout(const Duration(seconds: 45), onTimeout: () => false);
  }

  Future<void> privacyOptions() async {
    if (!enabled || _busy) return;
    try {
      await _consent();
      ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (_) { /* unavailable offline */ }
  }

  Future<bool> watch() async {
    if (!enabled || _busy) return false;
    _busy = true;
    try {
      if (!await _consent()) return false;
      if (!_initialized) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
      final loaded = Completer<RewardedAd?>();
      await RewardedAd.load(
        adUnitId: _test ? _testUnit : _unit,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (loaded.isCompleted) { ad.dispose(); } else { loaded.complete(ad); }
          },
          onAdFailedToLoad: (_) { if (!loaded.isCompleted) loaded.complete(null); },
        ),
      );
      final ad = await loaded.future.timeout(const Duration(seconds: 20),
          onTimeout: () { if (!loaded.isCompleted) loaded.complete(null); return null; });
      if (ad == null) return false;
      final finished = Completer<bool>();
      var earned = false;
      ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          if (!finished.isCompleted) finished.complete(earned);
        },
        onAdFailedToShowFullScreenContent: (ad, _) {
          ad.dispose();
          if (!finished.isCompleted) finished.complete(false);
        },
      );
      try {
        await ad.show(onUserEarnedReward: (_, reward) { earned = true; });
      } catch (_) { ad.dispose(); return false; }
      return await finished.future;
    } catch (_) {
      return false;
    } finally { _busy = false; }
  }
}
