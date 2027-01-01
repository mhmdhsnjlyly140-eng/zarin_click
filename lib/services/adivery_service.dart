import 'package:adivery/adivery.dart';
import 'package:adivery/adivery_ads.dart';
import 'package:flutter/foundation.dart';

class AdiveryService {
  static const String appId = '7c11f7c1-3e53-4af3-9cb1-40ce20eb96d8';
  static const String placementId = '218fa24b-e5dd-4e95-a9ef-d413433a33fc';

  static bool _initialized = false;
  static void Function(bool rewarded)? _onClosed;

  static void init() {
    if (_initialized) return;
    _initialized = true;

    AdiveryPlugin.initialize(appId);
    AdiveryPlugin.setLoggingEnabled(true);
    AdiveryPlugin.prepareRewardedAd(placementId);

    AdiveryPlugin.addListener(
      onRewardedLoaded: (placement) {
        debugPrint('Adivery: loaded $placement');
      },
      onRewardedClosed: (placement, isRewarded) {
        debugPrint('Adivery: closed rewarded=$isRewarded');
        if (_onClosed != null) {
          _onClosed!(isRewarded);
          _onClosed = null;
        }
        AdiveryPlugin.prepareRewardedAd(placementId);
      },
      onError: (placement, error) {
        debugPrint('Adivery error: $placement - $error');
        if (_onClosed != null) {
          _onClosed!(false);
          _onClosed = null;
        }
      },
    );
  }

  static Future<void> showRewarded({
    required void Function(bool rewarded) onResult,
  }) async {
    init();
    _onClosed = onResult;

    final bool? loaded = await AdiveryPlugin.isLoaded(placementId);
    if (loaded == true) {
      AdiveryPlugin.show(placementId);
    } else {
      AdiveryPlugin.prepareRewardedAd(placementId);
      await Future.delayed(const Duration(seconds: 2));
      final bool? loaded2 = await AdiveryPlugin.isLoaded(placementId);
      if (loaded2 == true) {
        AdiveryPlugin.show(placementId);
      } else {
        if (_onClosed != null) {
          _onClosed!(false);
          _onClosed = null;
        }
      }
    }
  }
}