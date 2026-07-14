import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/game/player_data.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('PlayerData', () {
    test('should load with default values', () async {
      final playerData = PlayerData();
      await playerData.loadData();
      
      expect(playerData.coins, 0);
      expect(playerData.highScore, 0);
      expect(playerData.totalGamesPlayed, 0);
    });

    test('should add coins correctly', () async {
      final playerData = PlayerData();
      await playerData.loadData();
      
      final beforeCoins = playerData.coins;
      playerData.addCoins(100);
      
      expect(playerData.coins, beforeCoins + 100);
    });

    test('should update high score correctly', () async {
      final playerData = PlayerData();
      await playerData.loadData();
      
      playerData.updateHighScore(50);
      expect(playerData.highScore, 50);
      
      // Ne pas diminuer
      playerData.updateHighScore(30);
      expect(playerData.highScore, 50);
      
      // Augmenter
      playerData.updateHighScore(100);
      expect(playerData.highScore, 100);
    });

    test('should unlock skin', () async {
      final playerData = PlayerData();
      await playerData.loadData();
      
      expect(playerData.unlockedSkins, contains('default'));
      
      playerData.unlockSkin('golden_bird');
      expect(playerData.unlockedSkins, contains('golden_bird'));
    });

    test('should get score stats', () async {
      final playerData = PlayerData();
      await playerData.loadData();
      
      playerData.updateHighScore(50);
      playerData.updateHighScore(30);
      playerData.updateHighScore(100);
      
      final stats = playerData.getScoreStats();
      expect(stats, isA<Map<String, dynamic>>());
      expect(stats['count'], 3);
    });
  });
}

