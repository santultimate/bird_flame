import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/game/difficulty_manager.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DifficultyManager.initialize();
  });

  group('DifficultyManager', () {
    test('defaults to normal', () {
      expect(DifficultyManager.currentDifficulty, DifficultyLevel.normal);
    });

    test('uses single DifficultyLevel source for settings', () {
      final settings = DifficultyManager.getGameSettings();
      expect(settings['gameSpeed'], DifficultyLevel.normal.gameSpeed);
      expect(settings['pipeInterval'], DifficultyLevel.normal.pipeInterval);
      expect(settings['scoreMultiplier'], 1.0);
    });

    test('unlocks hard at 50 and extreme at 100', () async {
      expect(DifficultyManager.isDifficultyUnlocked(DifficultyLevel.hard), false);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.extreme), false);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.nightmare),
          false);

      await DifficultyManager.updateHighScore(50);
      expect(DifficultyManager.isDifficultyUnlocked(DifficultyLevel.hard), true);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.extreme),
          false);

      await DifficultyManager.updateHighScore(100);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.extreme), true);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.nightmare),
          false);

      await DifficultyManager.updateHighScore(150);
      expect(
          DifficultyManager.isDifficultyUnlocked(DifficultyLevel.nightmare),
          true);
    });

    test('nightmare settings are harder than extreme', () {
      expect(DifficultyLevel.nightmare.gameSpeed,
          greaterThan(DifficultyLevel.extreme.gameSpeed));
      expect(DifficultyLevel.nightmare.pipeInterval,
          lessThan(DifficultyLevel.extreme.pipeInterval));
    });
  });
}
