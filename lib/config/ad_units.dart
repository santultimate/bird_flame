import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:flutter/foundation.dart';

/// Ad unit IDs — test by default, production via `--dart-define`.
///
/// Example release build:
/// ```
/// flutter build apk \
///   --dart-define=ADMOB_USE_PROD=true \
///   --dart-define=ADMOB_BANNER_ID=ca-app-pub-xxx/yyy \
///   --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-xxx/yyy \
///   --dart-define=ADMOB_REWARDED_ID=ca-app-pub-xxx/yyy
/// ```
class AdUnits {
  AdUnits._();

  static const bool useProd = bool.fromEnvironment(
    'ADMOB_USE_PROD',
    defaultValue: false,
  );

  static const String _prodBanner =
      String.fromEnvironment('ADMOB_BANNER_ID', defaultValue: '');
  static const String _prodInterstitial =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ID', defaultValue: '');
  static const String _prodRewarded =
      String.fromEnvironment('ADMOB_REWARDED_ID', defaultValue: '');

  // Google sample test units
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static bool get isUsingTestIds {
    if (!useProd) return true;
    return _prodBanner.isEmpty ||
        _prodInterstitial.isEmpty ||
        _prodRewarded.isEmpty;
  }

  static String get banner {
    if (useProd && _prodBanner.isNotEmpty) return _prodBanner;
    return _testBanner;
  }

  static String get interstitial {
    if (useProd && _prodInterstitial.isNotEmpty) return _prodInterstitial;
    return _testInterstitial;
  }

  static String get rewarded {
    if (useProd && _prodRewarded.isNotEmpty) return _prodRewarded;
    return _testRewarded;
  }

  static void logStatus() {
    if (kDebugMode) {
      // ignore: avoid_print
      print(
        'AdUnits: ${isUsingTestIds ? "TEST" : "PROD"} '
        '(banner=${banner.substring(banner.length - 6)})',
      );
    }
  }
}

/// Retention-aware ad reward amounts.
class AdRewardTable {
  static int rewardedCoins() {
    final bonuses = RetentionManager.getLevelBonuses();
    final multiplier = (bonuses['coinMultiplier'] as num?)?.toDouble() ?? 1.0;
    return (Economy.rewardedAdBaseCoins * multiplier).round();
  }
}
