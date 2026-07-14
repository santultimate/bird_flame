import 'package:bird_flame/services/power_up_manager.dart';
import 'package:flutter/material.dart';

class PowerUpOverlay extends StatelessWidget {
  final VoidCallback onSlowMotionPressed;
  final VoidCallback onDoublePointsPressed;
  final VoidCallback onShieldPressed;

  const PowerUpOverlay({
    super.key,
    required this.onSlowMotionPressed,
    required this.onDoublePointsPressed,
    required this.onShieldPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 10,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPowerUpButton(
            icon: Icons.slow_motion_video,
            label: 'Slow\nMotion',
            count: PowerUpManager.slowMotionCount,
            color: Colors.blue,
            onPressed: onSlowMotionPressed,
          ),
          const SizedBox(height: 8),
          _buildPowerUpButton(
            icon: Icons.star,
            label: 'x2\nPoints',
            count: PowerUpManager.doublePointsCount,
            color: Colors.amber,
            onPressed: onDoublePointsPressed,
          ),
          const SizedBox(height: 8),
          _buildPowerUpButton(
            icon: Icons.shield,
            label: 'Shield',
            count: PowerUpManager.shieldCount,
            color: Colors.green,
            onPressed: onShieldPressed,
          ),
          const SizedBox(height: 8),
          // Indicateur si un power-up est actif
          if (PowerUpManager.isActive)
            _buildActiveIndicator(),
        ],
      ),
    );
  }

  Widget _buildPowerUpButton({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final hasStock = count > 0;
    final isActive = PowerUpManager.activeType == _getPowerUpType(icon);

    return GestureDetector(
      onTap: hasStock ? onPressed : null,
      child: Container(
        width: 70,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: hasStock
              ? color.withOpacity(isActive ? 0.9 : 0.7)
              : Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            if (hasStock && !isActive)
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            if (isActive)
              const BoxShadow(
                color: Colors.white,
                blurRadius: 10,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: hasStock ? Colors.white : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: hasStock ? Colors.white : Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: hasStock ? Colors.black.withOpacity(0.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveIndicator() {
    final duration = PowerUpManager.durationRemaining;
    final type = PowerUpManager.activeType;

    String label;
    IconData icon;
    Color color;

    switch (type) {
      case 'slowMotion':
        label = 'Slow Motion';
        icon = Icons.slow_motion_video;
        color = Colors.blue;
        break;
      case 'doublePoints':
        label = 'x2 Points';
        icon = Icons.star;
        color = Colors.amber;
        break;
      case 'shield':
        label = 'Shield';
        icon = Icons.shield;
        color = Colors.green;
        break;
      default:
        label = 'Active';
        icon = Icons.power;
        color = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            '$label: ${duration}s',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _getPowerUpType(IconData icon) {
    switch (icon) {
      case Icons.slow_motion_video:
        return 'slowMotion';
      case Icons.star:
        return 'doublePoints';
      case Icons.shield:
        return 'shield';
      default:
        return '';
    }
  }
}

