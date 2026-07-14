import 'dart:math';

import 'package:bird_flame/components/background.dart';
import 'package:bird_flame/components/bird.dart';
import 'package:bird_flame/components/clouds.dart';
import 'package:bird_flame/components/ground.dart';
import 'package:bird_flame/components/juice_fx.dart';
import 'package:bird_flame/components/pipe_group.dart';
import 'package:bird_flame/components/powerup_hud.dart';
import 'package:bird_flame/game/audio_manager.dart';
import 'package:bird_flame/game/bird_skins.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/game/theme_manager.dart';
import 'package:bird_flame/game/wind_system.dart';
import 'package:bird_flame/screens/game_over_screen.dart';
import 'package:bird_flame/services/onboarding_service.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/revive_manager.dart';
import 'package:bird_flame/services/vibration_manager.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';

class FlutyBirdGame extends FlameGame with TapDetector, HasCollisionDetection {
  late Bird bird;
  late TextComponent score;
  TextComponent? readyHint;
  late WindSystem wind;
  late WindVisual windVisual;

  Timer interval = Timer(1.5, repeat: true);
  bool isHit = false;

  /// Frozen until first tap / onboarding dismiss.
  bool waitingForStart = true;

  double _shakeTime = 0;
  double _shakeDuration = 0;
  double _shakeIntensity = 0;
  final _shakeRandom = Random();

  @override
  Future<void> onLoad() async {
    // Managers already warmed in main(); re-init is idempotent where needed.
    await AudioManager.initialize();
    await ThemeManager.initialize();
    await DifficultyManager.initialize();
    await VibrationManager.initialize();
    await BirdSkinManager.initialize();
    await PowerUpManager.initialize();

    wind = WindSystem();
    windVisual = WindVisual();

    addAll([
      Background(),
      Clouds(),
      Ground(),
      bird = Bird(),
      score = buildScore(),
      wind,
      windVisual,
      PowerUpHUD(),
    ]);

    final pipeInterval =
        DifficultyManager.getGameSettings()['pipeInterval'] as double;
    interval = Timer(pipeInterval, repeat: true);
    interval.onTick = () {
      if (!waitingForStart && !isHit) add(PipeGround());
    };

    pauseEngine();
    waitingForStart = true;
    _showReadyHint();
  }

  void _showReadyHint() {
    readyHint?.removeFromParent();
    readyHint = TextComponent(
      text: 'Touche pour commencer',
      position: Vector2(size.x / 2, size.y * 0.55),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          fontFamily: 'Game',
          color: Colors.white.withOpacity(0.9),
        ),
      ),
    );
    add(readyHint!);
  }

  void _hideReadyHint() {
    readyHint?.removeFromParent();
    readyHint = null;
  }

  TextComponent buildScore() {
    return TextComponent(
      text: 'Score: 0',
      position: Vector2(size.x / 2, size.y * 0.1),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          fontFamily: 'Game',
        ),
      ),
    );
  }

  void startRun() {
    if (!waitingForStart) return;
    waitingForStart = false;
    _hideReadyHint();
    if (paused) resumeEngine();
  }

  void shake({double intensity = 8, double duration = 0.2}) {
    if (OnboardingService.reduceMotion) return;
    _shakeIntensity = intensity;
    _shakeDuration = duration;
    _shakeTime = duration;
  }

  void spawnBurst(Vector2 origin,
      {Color color = Colors.amber, int count = 10}) {
    if (OnboardingService.reduceMotion) return;
    add(BurstParticles(origin: origin, color: color, count: count));
  }

  @override
  void onTap() {
    super.onTap();
    if (isHit) return;
    if (waitingForStart) {
      startRun();
    }
    if (paused) return;
    bird.fly();
    VibrationManager.lightVibration();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!paused && !waitingForStart) {
      interval.update(dt);
    }
    score.text = 'Score: ${bird.score}';

    if (_shakeTime > 0) {
      _shakeTime -= dt;
      final t = (_shakeTime / _shakeDuration).clamp(0.0, 1.0);
      final mag = _shakeIntensity * t;
      camera.viewfinder.position = Vector2(
        (_shakeRandom.nextDouble() - 0.5) * 2 * mag,
        (_shakeRandom.nextDouble() - 0.5) * 2 * mag,
      );
      if (_shakeTime <= 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }
  }

  void reset() {
    isHit = false;
    waitingForStart = true;
    bird.reset();
    wind.reset();
    children.whereType<PipeGround>().forEach((pipe) => pipe.removeFromParent());
    children.whereType<ScorePopup>().forEach((p) => p.removeFromParent());
    children.whereType<BurstParticles>().forEach((p) => p.removeFromParent());

    final pipeInterval =
        DifficultyManager.getGameSettings()['pipeInterval'] as double;
    interval = Timer(pipeInterval, repeat: true);
    interval.onTick = () {
      if (!waitingForStart && !isHit) add(PipeGround());
    };

    PowerUpManager.reset();
    ReviveManager.reset();
    camera.viewfinder.position = Vector2.zero();
    pauseEngine();
    _showReadyHint();
  }

  void resumeGame() {
    isHit = false;
    waitingForStart = false;
    bird.position = Vector2(50, size.y / 2 - bird.size.y / 2);
    bird.velocityY = 0;
    bird.angle = 0;
    wind.reset();
    camera.viewfinder.position = Vector2.zero();

    overlays.remove(GameOverScreen.id);
    if (paused) {
      resumeEngine();
    }
  }
}
