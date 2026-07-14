import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/services/economy_service.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/premium_service.dart';
import 'package:bird_flame/services/revive_manager.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PowerUpManager.initialize();
    await PremiumService.initialize();
    ReviveManager.reset();
  });

  tearDown(() {
    ReviveManager.reset();
  });

  group('ReviveManager', () {
    test('power-up revive unavailable without stock', () {
      expect(ReviveManager.canReviveWithPowerUp(), false);
    });

    test('power-up revive available after add', () async {
      await PowerUpManager.addPowerUp('revive', 1);
      expect(ReviveManager.canReviveWithPowerUp(), true);
    });

    test('blocks second revive in same run', () async {
      await PowerUpManager.addPowerUp('revive', 1);
      final ok = await ReviveManager.reviveWithPowerUp();
      expect(ok, true);
      expect(ReviveManager.hasUsedRevive, true);
      expect(ReviveManager.canReviveWithPowerUp(), false);
    });

    test('reset clears revive lock', () async {
      await PowerUpManager.addPowerUp('revive', 1);
      await ReviveManager.reviveWithPowerUp();
      ReviveManager.reset();
      expect(ReviveManager.hasUsedRevive, false);
    });
  });

  group('EconomyService', () {
    test('caps coins per run', () {
      final coins = EconomyService.coinsForRun(
        score: 500,
        perfectPasses: 50,
        newAchievements: 10,
      );
      expect(coins, Economy.maxCoinsPerRun);
    });

    test('rewards score + perfects + achievements', () {
      final coins = EconomyService.coinsForRun(
        score: 10,
        perfectPasses: 2,
        newAchievements: 1,
      );
      expect(
        coins,
        10 + (2 * Economy.coinsPerPerfectPass) + Economy.coinsPerAchievement,
      );
    });

    test('power-up costs match economy table', () {
      expect(EconomyService.powerUpCost('shield'), Economy.powerUpCost);
      expect(EconomyService.powerUpCost('revive'), Economy.revivePowerUpCost);
    });
  });
}
