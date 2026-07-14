import 'package:bird_flame/services/power_up_manager.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

class PowerUpHUD extends Component with HasGameRef, TapCallbacks {
  // Zones de clic pour les boutons
  final Rect _slowMotionButtonRect = const Rect.fromLTWH(20, 0, 60, 35);
  final Rect _doublePointsButtonRect = const Rect.fromLTWH(20, 40, 60, 35);
  final Rect _shieldButtonRect = const Rect.fromLTWH(20, 80, 60, 35);
  
  @override
  Future<void> onLoad() async {
    // Ajouter ici si besoin
  }
  
  @override
  bool onTapDown(TapDownEvent event) {
    final screenPos = event.canvasPosition;
    // Ajuster pour la position réelle (gameRef.size.y - 120)
    final adjustedY = screenPos.y - (gameRef.size.y - 120);
    final tapPos = Offset(screenPos.x, adjustedY);
    
    // Vérifier quel bouton a été cliqué
    if (_slowMotionButtonRect.contains(tapPos)) {
      if (PowerUpManager.hasPowerUp('slowMotion')) {
        PowerUpManager.activate('slowMotion', 5);
        return true;
      }
    } else if (_doublePointsButtonRect.contains(tapPos)) {
      if (PowerUpManager.hasPowerUp('doublePoints')) {
        PowerUpManager.activate('doublePoints', 5);
        return true;
      }
    } else if (_shieldButtonRect.contains(tapPos)) {
      if (PowerUpManager.hasPowerUp('shield')) {
        PowerUpManager.activate('shield', 5);
        return true;
      }
    }
    
    return false;
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final activePaint = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.fill;

    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: 12,
      fontWeight: FontWeight.bold,
      shadows: [
        Shadow(
          color: Colors.black.withOpacity(0.8),
          blurRadius: 3,
          offset: const Offset(1, 1),
        ),
      ],
    );

    // Position en bas à gauche
    final startX = 20.0;
    final startY = gameRef.size.y - 120.0;

    // Boutons power-ups
    _renderPowerUpButton(
      canvas,
      startX,
      startY,
      Icons.slow_motion_video,
      'Slow',
      PowerUpManager.slowMotionCount,
      PowerUpManager.activeType == 'slowMotion',
      paint,
      activePaint,
      textStyle,
    );

    _renderPowerUpButton(
      canvas,
      startX,
      startY + 40,
      Icons.star,
      '2x',
      PowerUpManager.doublePointsCount,
      PowerUpManager.activeType == 'doublePoints',
      paint,
      activePaint,
      textStyle,
    );

    _renderPowerUpButton(
      canvas,
      startX,
      startY + 80,
      Icons.shield,
      'Shield',
      PowerUpManager.shieldCount,
      PowerUpManager.activeType == 'shield',
      paint,
      activePaint,
      textStyle,
    );

    // Indicateur actif
    if (PowerUpManager.isActive) {
      final duration = PowerUpManager.durationRemaining;
      final indicatorText = '${duration}s';
      
      canvas.drawRect(
        Rect.fromLTWH(startX, startY - 25, 60, 20),
        activePaint,
      );
      
      final textSpan = TextSpan(
        text: indicatorText,
        style: textStyle.copyWith(fontSize: 14),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(startX + 30 - textPainter.width / 2, startY - 20),
      );
    }
  }

  void _renderPowerUpButton(
    Canvas canvas,
    double x,
    double y,
    IconData icon,
    String label,
    int count,
    bool isActive,
    Paint paint,
    Paint activePaint,
    TextStyle textStyle,
  ) {
    final hasStock = count > 0;

    // Fond du bouton
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 60, 35),
        const Radius.circular(8),
      ),
      hasStock && isActive
          ? activePaint
          : Paint()
            ..color = hasStock ? Colors.blue.withOpacity(0.7) : Colors.grey.withOpacity(0.3),
    );

    // Bordure si actif
    if (isActive) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 60, 35),
          const Radius.circular(8),
        ),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Texte du count
    final countText = '$count';
    final textSpan = TextSpan(text: countText, style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x + 50 - textPainter.width, y + 2),
    );

    // Label
    final labelSpan = TextSpan(text: label, style: textStyle);
    final labelPainter = TextPainter(
      text: labelSpan,
      textDirection: TextDirection.ltr,
    );
    labelPainter.layout();
    labelPainter.paint(
      canvas,
      Offset(x + 5, y + 15),
    );
  }
}

