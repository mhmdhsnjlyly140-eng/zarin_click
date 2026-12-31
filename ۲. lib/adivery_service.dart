import 'package:adivery_ads/adivery.dart';
import 'package:adivery_ads/adivery_ads.dart';
import 'package:flutter/foundation.dart';

class AdiveryService {
  static const String APP_ID = '7c11f7c1-3e53-4af3-9cb1-40ce20eb96d8';
  static const String REWARDED_PLACEMENT_ID = '218fa24b-e5dd-4e95-a9ef-d413433a33fc';

  static bool _initialized = false;
  static void Function(bool rewarded)? _onRewardedClosed;

  static void init() {
    if (_initialized) return;
    _initialized = true;

    AdiveryPlugin.initialize(APP_ID);
    AdiveryPlugin.setLoggingEnabled(true);
    AdiveryPlugin.prepareRewardedAd(REWARDED_PLACEMENT_ID);

    AdiveryPlugin.addListener(
      onRewardedLoaded: (placementId) {
        debugPrint('Adivery: Rewarded loaded - $placementId');
      },
      onRewardedClosed: (placementId, isRewarded) {
        debugPrint('Adivery: Rewarded closed - rewarded: $isRewarded');
        if (_onRewardedClosed != null) {
          _onRewardedClosed!(isRewarded);
          _onRewardedClosed = null;
        }
        AdiveryPlugin.prepareRewardedAd(REWARDED_PLACEMENT_ID);
      },
      onError: (placementId, error) {
        debugPrint('Adivery: Error - $placementId - $error');
      },
    );
  }

  static void showRewarded({required void Function(bool rewarded) onRewarded}) {
    init();
    _onRewardedClosed = onRewarded;

    AdiveryPlugin.isLoaded(REWARDED_PLACEMENT_ID).then((isLoaded) {
      if (isLoaded == true) {
        AdiveryPlugin.show(REWARDED_PLACEMENT_ID);
      } else {
        AdiveryPlugin.prepareRewardedAd(REWARDED_PLACEMENT_ID);
        Future.delayed(const Duration(seconds: 2), () {
          AdiveryPlugin.isLoaded(REWARDED_PLACEMENT_ID).then((loaded) {
            if (loaded == true) {
              AdiveryPlugin.show(REWARDED_PLACEMENT_ID);
            } else {
              if (_onRewardedClosed != null) {
                _onRewardedClosed!(false);
                _onRewardedClosed = null;
              }
            }
          });
        });
      }
    });
  }
}