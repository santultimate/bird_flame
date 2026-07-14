import 'dart:async';

import 'package:bird_flame/game/audio_manager.dart';
import 'package:bird_flame/game/bird_movement.dart';
import 'package:bird_flame/game/bird_skins.dart';
import 'package:bird_flame/game/config.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/screens/game_over_screen.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/vibration_manager.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/painting.dart';

class Bird extends SpriteGroupComponent<BirdMovement>
    with HasGameRef<FlutyBirdGame>, CollisionCallbacks {
  Bird();

  int score = 0;
  int pipesPassed = 0;
  int perfectPasses = 0;
  int perfectStreak = 0;
  double startTime = 0;
  double gameTime = 0;
  bool isPerfectGame = true;

  /// Vertical velocity in px/s (positive = down).
  double velocityY = 0;

  @override
  FutureOr<void> onLoad() async {
    await _loadBirdSprites();

    size = Vector2(50, 40);
    position = Vector2(50, gameRef.size.y / 2 - size.y / 2);

    current = BirdMovement.middle;
    startTime = DateTime.now().millisecondsSinceEpoch.toDouble();
    velocityY = 0;

    add(CircleHitbox());
  }

  Future<void> _loadBirdSprites() async {
    final skinInfo = BirdSkinManager.getSkinInfo(BirdSkinManager.selectedSkin);

    final birdMidFlap = await Flame.images.load(skinInfo.midFlapImage);
    final birdUpFlap = await Flame.images.load(skinInfo.upFlapImage);
    final birdDownFlap = await Flame.images.load(skinInfo.downFlapImage);

    sprites = {
      BirdMovement.middle: Sprite(birdMidFlap),
      BirdMovement.up: Sprite(birdUpFlap),
      BirdMovement.down: Sprite(birdDownFlap),
    };
  }

  Future<void> changeSkin(BirdSkin skin) async {
    final previousSkin = BirdSkinManager.selectedSkin;
    await BirdSkinManager.setSelectedSkin(skin);

    if (previousSkin != skin) {
      await _loadBirdSprites();
    }
  }

  void fly() {
    final settings = DifficultyManager.getGameSettings();
    final impulse = settings['flapImpulse'] as double;
    velocityY = impulse;
    current = BirdMovement.up;
    angle = -0.35;
    AudioManager.playFly();
  }

  /// Extra vertical force from wind gusts (px/s² * dt applied upstream).
  void applyWind(double forcePerSecond, double dt) {
    velocityY += forcePerSecond * dt;
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (PowerUpManager.hasProtection()) {
      PowerUpManager.deactivate();
      VibrationManager.lightVibration();
      gameRef.spawnBurst(
        position + size / 2,
        color: const Color(0xFF64B5F6),
      );
      return;
    }

    gameOver();
  }

  void reset() {
    position = Vector2(50, gameRef.size.y / 2 - size.y / 2);
    velocityY = 0;
    angle = 0;
    score = 0;
    pipesPassed = 0;
    perfectPasses = 0;
    perfectStreak = 0;
    startTime = DateTime.now().millisecondsSinceEpoch.toDouble();
    gameTime = 0;
    isPerfectGame = true;
    current = BirdMovement.middle;
  }

  void gameOver() {
    gameTime = (DateTime.now().millisecondsSinceEpoch - startTime) / 1000;
    perfectStreak = 0;
    AudioManager.playCollision();
    VibrationManager.strongVibration();
    gameRef.shake(intensity: 12, duration: 0.28);
    gameRef.overlays.add(GameOverScreen.id);
    gameRef.pauseEngine();
    gameRef.isHit = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final settings = DifficultyManager.getGameSettings();
    final speedMultiplier = PowerUpManager.getGameSpeedMultiplier();
    final gravity = settings['gravity'] as double;
    final maxFall = settings['maxFallSpeed'] as double;

    if (gameRef.wind.isGusting) {
      applyWind(gameRef.wind.gustForce, dt * speedMultiplier);
    }

    velocityY += gravity * dt * speedMultiplier;
    velocityY = velocityY.clamp(-Config.maxUpwardSpeed, maxFall);
    position.y += velocityY * dt * speedMultiplier;

    // Tilt toward velocity for readability
    final targetAngle = (velocityY / maxFall).clamp(-1.0, 1.0) * 0.7;
    angle += (targetAngle - angle) * (8 * dt);

    if (velocityY > 80) {
      current = BirdMovement.down;
    } else if (velocityY < -40) {
      current = BirdMovement.up;
    } else {
      current = BirdMovement.middle;
    }

    if (position.y < 1) {
      gameOver();
    }
  }
}
