import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/economy_service.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/premium_service.dart';

class ReviveManager {
  static bool _reviveUsedThisGame = false;

  static bool get hasUsedRevive => _reviveUsedThisGame;

  static bool canReviveWithPowerUp() {
    return !_reviveUsedThisGame && PowerUpManager.hasPowerUp('revive');
  }

  /// Premium: one free revive per run (no ad).
  static bool canRevivePremiumFree() {
    return !_reviveUsedThisGame && PremiumService.isPremium;
  }

  static bool canReviveViaAd() {
    if (_reviveUsedThisGame || PremiumService.isPremium) return false;
    // Show the option whenever ads are allowed; load failure is handled on tap.
    return AdManager.isEnabled;
  }

  static bool canReviveWithCoins(PlayerData data) {
    return !_reviveUsedThisGame &&
        EconomyService.canAfford(data, Economy.coinReviveCost);
  }

  static Future<bool> reviveWithPowerUp() async {
    if (!canReviveWithPowerUp()) return false;
    _reviveUsedThisGame = true;
    return true;
  }

  static bool revivePremiumFree() {
    if (!canRevivePremiumFree()) return false;
    _reviveUsedThisGame = true;
    return true;
  }

  static bool reviveWithCoins(PlayerData data) {
    if (!canReviveWithCoins(data)) return false;
    if (!EconomyService.spend(data, Economy.coinReviveCost)) return false;
    _reviveUsedThisGame = true;
    return true;
  }

  static Future<bool> reviveViaAd({
    required Function() onRewarded,
    required Function() onFailed,
  }) async {
    if (!canReviveViaAd()) {
      onFailed();
      return false;
    }

    return AdManager.showRewardedAd(
      onRewarded: () {
        _reviveUsedThisGame = true;
        onRewarded();
      },
      onFailed: onFailed,
    );
  }

  static void reset() {
    _reviveUsedThisGame = false;
  }

  static bool get anyOptionAvailable {
    return canReviveWithPowerUp() ||
        canRevivePremiumFree() ||
        canReviveViaAd();
  }
}
