import 'package:bird_flame/game/config.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/services/onboarding_service.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Periodic vertical gusts — signature twist for Bird Flame.
class WindSystem extends Component with HasGameRef<FlutyBirdGame> {
  final _random = Random();

  double _cooldown = 4.0;
  double _gustRemaining = 0;
  double _gustForce = 0; // signed: + down, - up
  bool get isGusting => _gustRemaining > 0;
  double get gustForce => _gustForce;

  @override
  void onMount() {
    super.onMount();
    _cooldown = DifficultyManager.currentDifficulty.windInterval * 0.6;
  }

  void reset() {
    _gustRemaining = 0;
    _gustForce = 0;
    _cooldown = DifficultyManager.currentDifficulty.windInterval;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.paused || gameRef.isHit || gameRef.waitingForStart) return;

    if (_gustRemaining > 0) {
      _gustRemaining -= dt;
      if (_gustRemaining <= 0) {
        _gustForce = 0;
        _cooldown = DifficultyManager.currentDifficulty.windInterval *
            (0.75 + _random.nextDouble() * 0.5);
      }
      return;
    }

    _cooldown -= dt;
    if (_cooldown <= 0) {
      _startGust();
    }
  }

  void _startGust() {
    final force = DifficultyManager.currentDifficulty.windForce;
    // Prefer upward gusts slightly (more readable recovery via flap)
    final upward = _random.nextDouble() < 0.6;
    _gustForce = upward ? -force : force;
    _gustRemaining = Config.windGustDuration;
  }
}

/// Lightweight scrolling streaks while a gust is active.
class WindVisual extends Component with HasGameRef<FlutyBirdGame> {
  final List<_Streak> _streaks = [];
  final _random = Random();

  @override
  void update(double dt) {
    super.update(dt);
    final wind = gameRef.wind;
    if (!wind.isGusting || OnboardingService.reduceMotion) {
      _streaks.clear();
      return;
    }

    if (_streaks.length < 14 && _random.nextDouble() < 0.4) {
      _streaks.add(_Streak(
        x: gameRef.size.x + _random.nextDouble() * 40,
        y: 40 + _random.nextDouble() * (gameRef.size.y - Config.groundHeight - 80),
        length: 24 + _random.nextDouble() * 36,
        speed: 280 + _random.nextDouble() * 160,
      ));
    }

    for (final s in _streaks) {
      s.x -= s.speed * dt;
    }
    _streaks.removeWhere((s) => s.x + s.length < 0);
  }

  @override
  void render(Canvas canvas) {
    if (_streaks.isEmpty) return;
    final upward = gameRef.wind.gustForce < 0;
    final paint = Paint()
      ..color = (upward ? const Color(0xAA90CAF9) : const Color(0xAAffcc80))
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final s in _streaks) {
      final dy = upward ? -8.0 : 8.0;
      canvas.drawLine(Offset(s.x, s.y), Offset(s.x - s.length, s.y + dy), paint);
    }
  }
}

class _Streak {
  double x;
  double y;
  double length;
  double speed;

  _Streak({
    required this.x,
    required this.y,
    required this.length,
    required this.speed,
  });
}
