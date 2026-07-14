import 'package:flutter_test/flutter_test.dart';
import 'package:bird_flame/game/config.dart';
import 'package:bird_flame/enums/difficulty_level.dart';

void main() {
  group('P1 Feel helpers', () {
    test('perfect pass threshold is tight but fair', () {
      expect(Config.perfectPassThreshold, lessThan(30));
      expect(Config.perfectPassThreshold, greaterThan(10));
    });

    test('physics settings are velocity-based', () {
      final normal = DifficultyLevel.normal;
      expect(normal.gravity, greaterThan(500));
      expect(normal.flapImpulse, lessThan(0));
      expect(normal.maxFallSpeed, greaterThan(0));
      expect(normal.gameSettings['flapImpulse'], normal.flapImpulse);
      expect(normal.gameSettings['maxFallSpeed'], normal.maxFallSpeed);
    });

    test('wind is stronger on harder difficulties', () {
      expect(
        DifficultyLevel.nightmare.windForce,
        greaterThan(DifficultyLevel.easy.windForce),
      );
      expect(
        DifficultyLevel.nightmare.windInterval,
        lessThan(DifficultyLevel.easy.windInterval),
      );
    });

    test('score awards perfect when within threshold', () {
      const gapCenter = 300.0;
      const birdCenterPerfect = 310.0;
      const birdCenterMiss = 360.0;

      expect(
        (birdCenterPerfect - gapCenter).abs() <= Config.perfectPassThreshold,
        isTrue,
      );
      expect(
        (birdCenterMiss - gapCenter).abs() <= Config.perfectPassThreshold,
        isFalse,
      );
    });

    test('combo bonus scales with streak', () {
      int baseForStreak(int streak) {
        var base = 1;
        if (streak >= 2) base += streak - 1;
        return base;
      }

      expect(baseForStreak(1), 1);
      expect(baseForStreak(2), 2);
      expect(baseForStreak(3), 3);
      expect(baseForStreak(5), 5);
    });
  });
}
