import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/services/retention_manager.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await RetentionManager.initialize();
  });

  group('RetentionManager', () {
    test('should provide correct bonuses by level', () {
      final beginnerBonuses = RetentionManager.getLevelBonuses();
      expect(beginnerBonuses['coinMultiplier'], 1.0);
      expect(beginnerBonuses['adCooldown'], isA<int>());
    });

    test('should return available rewards', () {
      final rewards = RetentionManager.getAvailableRewards();
      expect(rewards, isA<List<RetentionReward>>());
    });

    test('should get retention stats', () {
      final stats = RetentionManager.getRetentionStats();
      expect(stats, isA<Map<String, dynamic>>());
      expect(stats.containsKey('dailyStreak'), true);
      expect(stats.containsKey('totalPlayTime'), true);
    });
  });
}

