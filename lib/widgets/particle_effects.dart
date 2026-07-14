import 'package:flutter/material.dart';
import 'dart:math' as math;

class ParticleSystem extends StatefulWidget {
  final int particleCount;
  final Duration duration;
  final Color particleColor;
  final double particleSize;
  final Offset startPosition;
  final Offset endPosition;
  final VoidCallback? onComplete;

  const ParticleSystem({
    super.key,
    this.particleCount = 20,
    this.duration = const Duration(milliseconds: 1000),
    this.particleColor = Colors.white,
    this.particleSize = 4.0,
    this.startPosition = Offset.zero,
    this.endPosition = const Offset(0, -100),
    this.onComplete,
  });

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _particles = List.generate(widget.particleCount, (index) {
      return Particle(
        startPosition: widget.startPosition,
        endPosition: widget.endPosition,
        color: widget.particleColor,
        size: widget.particleSize,
        random: math.Random(index),
      );
    });

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(
            particles: _particles,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  final Offset startPosition;
  final Offset endPosition;
  final Color color;
  final double size;
  final math.Random random;
  late final Offset velocity;
  late final double life;

  Particle({
    required this.startPosition,
    required this.endPosition,
    required this.color,
    required this.size,
    required this.random,
  }) {
    // Random velocity for each particle
    velocity = Offset(
      (random.nextDouble() - 0.5) * 100,
      (random.nextDouble() - 0.5) * 100,
    );
    life = random.nextDouble() * 0.5 + 0.5; // 0.5 to 1.0
  }

  Offset getPosition(double progress) {
    final basePosition = Offset.lerp(startPosition, endPosition, progress)!;
    final offset = velocity * progress * (1 - progress) * 2;
    return basePosition + offset;
  }

  double getOpacity(double progress) {
    if (progress > life) return 0.0;
    return (1 - progress / life).clamp(0.0, 1.0);
  }

  double getScale(double progress) {
    if (progress > life) return 0.0;
    return (1 - progress / life).clamp(0.0, 1.0);
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final position = particle.getPosition(progress);
      final opacity = particle.getOpacity(progress);
      final scale = particle.getScale(progress);

      if (opacity > 0) {
        final paint = Paint()
          ..color = particle.color.withOpacity(opacity)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          position,
          particle.size * scale,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ConfettiEffect extends StatefulWidget {
  final int confettiCount;
  final Duration duration;
  final List<Color> colors;
  final VoidCallback? onComplete;

  const ConfettiEffect({
    super.key,
    this.confettiCount = 50,
    this.duration = const Duration(milliseconds: 2000),
    this.colors = const [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
    ],
    this.onComplete,
  });

  @override
  State<ConfettiEffect> createState() => _ConfettiEffectState();
}

class _ConfettiEffectState extends State<ConfettiEffect>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<ConfettiPiece> _confetti;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _confetti = List.generate(widget.confettiCount, (index) {
      return ConfettiPiece(
        colors: widget.colors,
        random: math.Random(index),
      );
    });

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ConfettiPainter(
            confetti: _confetti,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class ConfettiPiece {
  final List<Color> colors;
  final math.Random random;
  late final Color color;
  late final Offset velocity;
  late final double rotation;
  late final double rotationSpeed;
  late final double size;

  ConfettiPiece({
    required this.colors,
    required this.random,
  }) {
    color = colors[random.nextInt(colors.length)];
    velocity = Offset(
      (random.nextDouble() - 0.5) * 200,
      random.nextDouble() * 300 + 100,
    );
    rotation = random.nextDouble() * 2 * math.pi;
    rotationSpeed = (random.nextDouble() - 0.5) * 10;
    size = random.nextDouble() * 8 + 4;
  }

  Offset getPosition(double progress) {
    return Offset(
      velocity.dx * progress,
      velocity.dy * progress - 0.5 * 980 * progress * progress, // Gravity
    );
  }

  double getRotation(double progress) {
    return rotation + rotationSpeed * progress;
  }

  double getOpacity(double progress) {
    return (1 - progress).clamp(0.0, 1.0);
  }
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiPiece> confetti;
  final double progress;

  ConfettiPainter({
    required this.confetti,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in confetti) {
      final position = piece.getPosition(progress);
      final rotation = piece.getRotation(progress);
      final opacity = piece.getOpacity(progress);

      if (opacity > 0 && position.dy < size.height) {
        canvas.save();
        canvas.translate(position.dx, position.dy);
        canvas.rotate(rotation);

        final paint = Paint()
          ..color = piece.color.withOpacity(opacity)
          ..style = PaintingStyle.fill;

        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.6,
          ),
          paint,
        );

        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class StarField extends StatefulWidget {
  final int starCount;
  final Duration animationDuration;
  final Color starColor;

  const StarField({
    super.key,
    this.starCount = 100,
    this.animationDuration = const Duration(seconds: 10),
    this.starColor = Colors.white,
  });

  @override
  State<StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<StarField> with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _stars = List.generate(widget.starCount, (index) {
      return Star(
        color: widget.starColor,
        random: math.Random(index),
      );
    });

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: StarFieldPainter(
            stars: _stars,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Star {
  final Color color;
  final math.Random random;
  late final Offset position;
  late final double size;
  late final double twinkleSpeed;

  Star({
    required this.color,
    required this.random,
  }) {
    position = Offset(
      random.nextDouble(),
      random.nextDouble(),
    );
    size = random.nextDouble() * 2 + 1;
    twinkleSpeed = random.nextDouble() * 2 + 1;
  }

  double getTwinkle(double progress) {
    return (math.sin(progress * twinkleSpeed * 2 * math.pi) + 1) / 2;
  }
}

class StarFieldPainter extends CustomPainter {
  final List<Star> stars;
  final double progress;

  StarFieldPainter({
    required this.stars,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final twinkle = star.getTwinkle(progress);
      final paint = Paint()
        ..color = star.color.withOpacity(twinkle * 0.8 + 0.2)
        ..style = PaintingStyle.fill;

      final position = Offset(
        star.position.dx * size.width,
        star.position.dy * size.height,
      );

      canvas.drawCircle(position, star.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}




