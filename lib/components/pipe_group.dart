import 'dart:async';
import 'dart:math';

import 'package:bird_flame/components/juice_fx.dart';
import 'package:bird_flame/components/pipe.dart';
import 'package:bird_flame/game/audio_manager.dart';
import 'package:bird_flame/game/config.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/game/pipe_position.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/vibration_manager.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class PipeGround extends PositionComponent with HasGameRef<FlutyBirdGame> {
  PipeGround();

  final _random = Random();
  bool scored = false;
  double gapCenterY = 0;
  double gapHalfHeight = 0;

  static const double pipeWidth = 50;

  @override
  FutureOr<void> onLoad() async {
    position.x = gameRef.size.x;

    final heightMinusGround = gameRef.size.y - Config.groundHeight;
    final spacing = 100 + _random.nextDouble() * (heightMinusGround / 4);
    final centerY =
        spacing + _random.nextDouble() * (heightMinusGround - spacing);

    gapCenterY = centerY;
    gapHalfHeight = spacing / 2;

    addAll([
      Pipe(pipePosition: PipePosition.top, height: centerY - spacing / 2),
      Pipe(
          pipePosition: PipePosition.bottom,
          height: heightMinusGround - (centerY + spacing / 2))
    ]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final settings = DifficultyManager.getGameSettings();
    final speedMultiplier = PowerUpManager.getGameSpeedMultiplier();
    position.x -= settings['gameSpeed']! * speedMultiplier * dt;

    // Score when bird clears the pipe column (immediate feedback)
    if (!scored &&
        !gameRef.isHit &&
        position.x + pipeWidth < gameRef.bird.position.x) {
      scored = true;
      awardScore();
    }

    if (position.x < -pipeWidth) {
      removeFromParent();
    }

    if (gameRef.isHit) {
      removeFromParent();
      gameRef.isHit = false;
    }
  }

  void awardScore() {
    final bird = gameRef.bird;
    final birdCenterY = bird.position.y + bird.size.y / 2;
    final distance = (birdCenterY - gapCenterY).abs();
    final isPerfect = distance <= Config.perfectPassThreshold;

    var basePoints = 1;
    if (isPerfect) {
      bird.perfectPasses++;
      bird.perfectStreak++;
      // Combo bonus after first perfect in a streak
      if (bird.perfectStreak >= 2) {
        basePoints += bird.perfectStreak - 1;
      }
    } else {
      bird.perfectStreak = 0;
      bird.isPerfectGame = false;
    }

    final difficultyMultiplier = DifficultyManager.getScoreMultiplier();
    final powerUpMultiplier = PowerUpManager.getScoreMultiplier();
    final pointsEarned =
        (basePoints * difficultyMultiplier * powerUpMultiplier).round();

    bird.score += pointsEarned;
    bird.pipesPassed++;

    AudioManager.playPoint();
    VibrationManager.mediumVibration();

    final popupPos = Vector2(
      bird.position.x + bird.size.x,
      bird.position.y,
    );

    if (isPerfect) {
      VibrationManager.lightVibration();
      gameRef.add(ScorePopup(
        position: popupPos,
        text: bird.perfectStreak >= 2
            ? 'PERFECT x${bird.perfectStreak}'
            : 'PERFECT',
        color: const Color(0xFFFFD54F),
        fontSize: 20,
      ));
      gameRef.spawnBurst(popupPos, color: const Color(0xFFFFD54F), count: 14);
      gameRef.shake(intensity: 3, duration: 0.08);
    } else {
      gameRef.add(ScorePopup(
        position: popupPos,
        text: '+$pointsEarned',
        color: Colors.white,
        fontSize: 18,
      ));
      gameRef.spawnBurst(popupPos, color: Colors.white, count: 6);
    }

    if (bird.score > 0 && bird.score % 10 == 0) {
      VibrationManager.successVibration();
      gameRef.shake(intensity: 5, duration: 0.12);
    }
  }
}
