import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Floating score / perfect label that rises and fades.
class ScorePopup extends TextComponent {
  ScorePopup({
    required Vector2 position,
    required String text,
    Color color = Colors.white,
    double fontSize = 22,
  }) : super(
          text: text,
          position: position,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Game',
              color: color,
              shadows: const [
                Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1)),
              ],
            ),
          ),
        );

  double _life = 0.7;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.y -= 40 * dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }
}

/// Simple burst of circles for score / perfect feedback.
class BurstParticles extends Component {
  BurstParticles({
    required Vector2 origin,
    Color color = Colors.amber,
    int count = 10,
  })  : _origin = origin.clone(),
        _color = color,
        _count = count;

  final Vector2 _origin;
  final Color _color;
  final int _count;
  final _random = Random();
  final List<_Particle> _particles = [];
  double _life = 0.45;

  @override
  Future<void> onLoad() async {
    for (var i = 0; i < _count; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final speed = 80 + _random.nextDouble() * 140;
      _particles.add(_Particle(
        pos: _origin.clone(),
        vel: Vector2(cos(angle), sin(angle)) * speed,
        radius: 2 + _random.nextDouble() * 3,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    for (final p in _particles) {
      p.pos += p.vel * dt;
      p.vel.y += 220 * dt;
    }
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (_life / 0.45).clamp(0.0, 1.0);
    final paint = Paint()..color = _color.withOpacity(opacity);
    for (final p in _particles) {
      canvas.drawCircle(Offset(p.pos.x, p.pos.y), p.radius, paint);
    }
  }
}

class _Particle {
  Vector2 pos;
  Vector2 vel;
  double radius;

  _Particle({required this.pos, required this.vel, required this.radius});
}
