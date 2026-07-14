import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/services/power_up_manager.dart';

void main() {
  // Utiliser des SharedPreferences en mémoire pour les tests
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PowerUpManager.initialize();
  });

  tearDown(() async {
    // Reset les power-ups après chaque test
    PowerUpManager.reset();
  });

  group('PowerUpManager', () {
    test('should initialize with zero power-ups', () {
      expect(PowerUpManager.slowMotionCount, 0);
      expect(PowerUpManager.doublePointsCount, 0);
      expect(PowerUpManager.shieldCount, 0);
      expect(PowerUpManager.reviveCount, 0);
    });

    test('should add power-ups correctly', () async {
      await PowerUpManager.addPowerUp('slowMotion', 5);
      await PowerUpManager.addPowerUp('doublePoints', 3);
      
      expect(PowerUpManager.slowMotionCount, 5);
      expect(PowerUpManager.doublePointsCount, 3);
      expect(PowerUpManager.shieldCount, 0);
    });

    test('should check if power-up is available', () {
      expect(PowerUpManager.hasPowerUp('slowMotion'), false);
      
      // Note: On ne peut pas tester addPowerUp ici car c'est async
      // Mais on peut tester la logique de hasPowerUp
    });

    test('should activate and deactivate power-ups', () async {
      // D'abord ajouter un power-up
      await PowerUpManager.addPowerUp('shield', 1);
      
      // Activer
      await PowerUpManager.activate('shield', 5);
      
      expect(PowerUpManager.isActive, true);
      expect(PowerUpManager.activeType, 'shield');
      expect(PowerUpManager.hasProtection(), true);
      
      // Désactiver
      PowerUpManager.deactivate();
      
      expect(PowerUpManager.isActive, false);
      expect(PowerUpManager.activeType, null);
      expect(PowerUpManager.hasProtection(), false);
    });

    test('should not activate if no power-up available', () async {
      await PowerUpManager.activate('slowMotion', 5);
      
      expect(PowerUpManager.isActive, false);
      expect(PowerUpManager.activeType, null);
    });

    test('should return correct multipliers', () async {
      await PowerUpManager.addPowerUp('slowMotion', 1);
      await PowerUpManager.addPowerUp('doublePoints', 1);
      
      // Test slow motion
      await PowerUpManager.activate('slowMotion', 5);
      expect(PowerUpManager.getGameSpeedMultiplier(), 0.5);
      
      PowerUpManager.deactivate();
      
      // Test double points
      await PowerUpManager.activate('doublePoints', 5);
      expect(PowerUpManager.getScoreMultiplier(), 2);
    });

    test('should migrate legacy PlayerData inventory keys', () async {
      SharedPreferences.setMockInitialValues({
        'slow_motion_count': 3,
        'double_points_count': 2,
        'shield_count': 1,
        'revive_count': 4,
      });
      await PowerUpManager.initialize();

      expect(PowerUpManager.slowMotionCount, 3);
      expect(PowerUpManager.doublePointsCount, 2);
      expect(PowerUpManager.shieldCount, 1);
      expect(PowerUpManager.reviveCount, 4);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('slow_motion_count'), isNull);
      expect(prefs.getInt('powerup_slowmotion_count'), 3);
    });

    test('should reset power-ups correctly', () async {
      await PowerUpManager.addPowerUp('shield', 1);
      await PowerUpManager.activate('shield', 5);
      
      expect(PowerUpManager.isActive, true);
      
      PowerUpManager.reset();
      
      expect(PowerUpManager.isActive, false);
      expect(PowerUpManager.activeType, null);
    });
  });
}

