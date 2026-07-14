enum PowerUpType {
  slowMotion,
  doublePoints,
  shield,
  revive,
  magnet,
  invincibility,
  speedBoost,
  coinMultiplier,
}

extension PowerUpTypeExtension on PowerUpType {
  String get displayName {
    switch (this) {
      case PowerUpType.slowMotion:
        return 'Ralentissement';
      case PowerUpType.doublePoints:
        return 'Points Doubles';
      case PowerUpType.shield:
        return 'Bouclier';
      case PowerUpType.revive:
        return 'Réanimation';
      case PowerUpType.magnet:
        return 'Aimant';
      case PowerUpType.invincibility:
        return 'Invincibilité';
      case PowerUpType.speedBoost:
        return 'Boost de Vitesse';
      case PowerUpType.coinMultiplier:
        return 'Multiplicateur de Pièces';
    }
  }

  String get description {
    switch (this) {
      case PowerUpType.slowMotion:
        return 'Ralentit le temps pendant 5 secondes';
      case PowerUpType.doublePoints:
        return 'Double les points pendant 5 secondes';
      case PowerUpType.shield:
        return 'Protège contre une collision';
      case PowerUpType.revive:
        return 'Continue après une collision';
      case PowerUpType.magnet:
        return 'Attire les pièces à proximité';
      case PowerUpType.invincibility:
        return 'Invincible pendant 3 secondes';
      case PowerUpType.speedBoost:
        return 'Augmente la vitesse de vol';
      case PowerUpType.coinMultiplier:
        return 'Double les pièces gagnées';
    }
  }

  String get icon {
    switch (this) {
      case PowerUpType.slowMotion:
        return '⏰';
      case PowerUpType.doublePoints:
        return '⭐';
      case PowerUpType.shield:
        return '🛡️';
      case PowerUpType.revive:
        return '❤️';
      case PowerUpType.magnet:
        return '🧲';
      case PowerUpType.invincibility:
        return '✨';
      case PowerUpType.speedBoost:
        return '⚡';
      case PowerUpType.coinMultiplier:
        return '💰';
    }
  }

  int get basePrice {
    switch (this) {
      case PowerUpType.slowMotion:
        return 25;
      case PowerUpType.doublePoints:
        return 25;
      case PowerUpType.shield:
        return 25;
      case PowerUpType.revive:
        return 50;
      case PowerUpType.magnet:
        return 30;
      case PowerUpType.invincibility:
        return 40;
      case PowerUpType.speedBoost:
        return 35;
      case PowerUpType.coinMultiplier:
        return 45;
    }
  }

  Duration get duration {
    switch (this) {
      case PowerUpType.slowMotion:
        return const Duration(seconds: 5);
      case PowerUpType.doublePoints:
        return const Duration(seconds: 5);
      case PowerUpType.shield:
        return const Duration(seconds: 10);
      case PowerUpType.revive:
        return const Duration(seconds: 1);
      case PowerUpType.magnet:
        return const Duration(seconds: 8);
      case PowerUpType.invincibility:
        return const Duration(seconds: 3);
      case PowerUpType.speedBoost:
        return const Duration(seconds: 6);
      case PowerUpType.coinMultiplier:
        return const Duration(seconds: 7);
    }
  }

  bool get isConsumable {
    switch (this) {
      case PowerUpType.slowMotion:
      case PowerUpType.doublePoints:
      case PowerUpType.shield:
      case PowerUpType.revive:
      case PowerUpType.magnet:
      case PowerUpType.invincibility:
      case PowerUpType.speedBoost:
      case PowerUpType.coinMultiplier:
        return true;
    }
  }

  int get rarity {
    switch (this) {
      case PowerUpType.slowMotion:
      case PowerUpType.doublePoints:
        return 1; // Common
      case PowerUpType.shield:
      case PowerUpType.magnet:
        return 2; // Uncommon
      case PowerUpType.speedBoost:
      case PowerUpType.coinMultiplier:
        return 3; // Rare
      case PowerUpType.invincibility:
      case PowerUpType.revive:
        return 4; // Epic
    }
  }

  String get rarityName {
    switch (rarity) {
      case 1:
        return 'Commun';
      case 2:
        return 'Peu Commun';
      case 3:
        return 'Rare';
      case 4:
        return 'Épique';
      default:
        return 'Légendaire';
    }
  }

  int get rarityColor {
    switch (rarity) {
      case 1:
        return 0xFF9E9E9E; // Grey
      case 2:
        return 0xFF4CAF50; // Green
      case 3:
        return 0xFF2196F3; // Blue
      case 4:
        return 0xFF9C27B0; // Purple
      default:
        return 0xFFFFD700; // Gold
    }
  }
}




