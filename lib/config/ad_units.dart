import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:flutter/foundation.dart';

/// Ad unit IDs — Google test units in debug/profile, Bird Flame's real
/// AdMob units (app ~9417671382) in release builds.
///
/// Force test ads in a release build with `--dart-define=ADMOB_USE_PROD=false`.
class AdUnits {
  AdUnits._();

  static const bool useProd = bool.fromEnvironment(
    'ADMOB_USE_PROD',
    defaultValue: kReleaseMode,
  );

  // Bird Flame (Android) — AdMob app ca-app-pub-7487587531173203~9417671382
  static const String _prodBanner = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-7487587531173203/4185380214', // BF_Banner
  );
  static const String _prodInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-7487587531173203/1423485502', // BF_Interstitial
  );
  static const String _prodRewarded = String.fromEnvironment(
    'ADMOB_REWARDED_ID',
    defaultValue: 'ca-app-pub-7487587531173203/9110403833', // BF_Rewarded
  );

  // Google sample test units
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  /// Real units exist only for Android; iOS keeps Google's test units.
  static bool get _prod =>
      useProd && defaultTargetPlatform == TargetPlatform.android;

  static bool get isUsingTestIds {
    if (!_prod) return true;
    return _prodBanner.isEmpty ||
        _prodInterstitial.isEmpty ||
        _prodRewarded.isEmpty;
  }

  static String get banner {
    if (_prod && _prodBanner.isNotEmpty) return _prodBanner;
    return _testBanner;
  }

  static String get interstitial {
    if (_prod && _prodInterstitial.isNotEmpty) return _prodInterstitial;
    return _testInterstitial;
  }

  static String get rewarded {
    if (_prod && _prodRewarded.isNotEmpty) return _prodRewarded;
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
