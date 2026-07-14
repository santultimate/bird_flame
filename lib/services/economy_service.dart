import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/game/player_data.dart';

class EconomyService {
  EconomyService._();

  /// Coins earned at end of a run.
  static int coinsForRun({
    required int score,
    required int perfectPasses,
    required int newAchievements,
  }) {
    final raw = (score * Economy.coinsPerScorePoint).round() +
        (perfectPasses * Economy.coinsPerPerfectPass) +
        (newAchievements * Economy.coinsPerAchievement);
    return raw.clamp(0, Economy.maxCoinsPerRun);
  }

  static int powerUpCost(String type) {
    return type == 'revive' ? Economy.revivePowerUpCost : Economy.powerUpCost;
  }

  static bool canAfford(PlayerData data, int cost) => data.coins >= cost;

  static bool spend(PlayerData data, int cost) => data.spendCoins(cost);

  static void grant(PlayerData data, int amount) {
    if (amount > 0) data.addCoins(amount);
  }
}
