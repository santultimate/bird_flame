enum BirdSkin {
  classic,
  blue,
  redMouth,
  golden,
  rainbow,
  ninja,
  fire,
  ice,
  electric,
  cosmic,
}

extension BirdSkinExtension on BirdSkin {
  String get displayName {
    switch (this) {
      case BirdSkin.classic:
        return 'Classique';
      case BirdSkin.blue:
        return 'Bleu';
      case BirdSkin.redMouth:
        return 'Bec Rouge';
      case BirdSkin.golden:
        return 'Doré';
      case BirdSkin.rainbow:
        return 'Arc-en-ciel';
      case BirdSkin.ninja:
        return 'Ninja';
      case BirdSkin.fire:
        return 'Feu';
      case BirdSkin.ice:
        return 'Glace';
      case BirdSkin.electric:
        return 'Électrique';
      case BirdSkin.cosmic:
        return 'Cosmique';
    }
  }

  String get description {
    switch (this) {
      case BirdSkin.classic:
        return 'L\'oiseau original';
      case BirdSkin.blue:
        return 'Un oiseau bleu élégant';
      case BirdSkin.redMouth:
        return 'Avec un bec rouge distinctif';
      case BirdSkin.golden:
        return 'Recouvert d\'or pur';
      case BirdSkin.rainbow:
        return 'Aux couleurs de l\'arc-en-ciel';
      case BirdSkin.ninja:
        return 'Maître des ombres';
      case BirdSkin.fire:
        return 'Enveloppé de flammes';
      case BirdSkin.ice:
        return 'Cristallin et froid';
      case BirdSkin.electric:
        return 'Chargé d\'énergie';
      case BirdSkin.cosmic:
        return 'Venu des étoiles';
    }
  }

  String get imagePrefix {
    switch (this) {
      case BirdSkin.classic:
        return 'bird';
      case BirdSkin.blue:
        return 'blue_bird';
      case BirdSkin.redMouth:
        return 'red-mouth_bird';
      case BirdSkin.golden:
        return 'golden_bird';
      case BirdSkin.rainbow:
        return 'rainbow_bird';
      case BirdSkin.ninja:
        return 'ninja_bird';
      case BirdSkin.fire:
        return 'fire_bird';
      case BirdSkin.ice:
        return 'ice_bird';
      case BirdSkin.electric:
        return 'electric_bird';
      case BirdSkin.cosmic:
        return 'cosmic_bird';
    }
  }

  String get midFlapImage => '${imagePrefix}_midflap.png';
  String get upFlapImage => '${imagePrefix}_upflap.png';
  String get downFlapImage => '${imagePrefix}_downflap.png';

  int get price {
    switch (this) {
      case BirdSkin.classic:
        return 0; // Free
      case BirdSkin.blue:
        return 50;
      case BirdSkin.redMouth:
        return 75;
      case BirdSkin.golden:
        return 150;
      case BirdSkin.rainbow:
        return 200;
      case BirdSkin.ninja:
        return 300;
      case BirdSkin.fire:
        return 500;
      case BirdSkin.ice:
        return 500;
      case BirdSkin.electric:
        return 750;
      case BirdSkin.cosmic:
        return 1000;
    }
  }

  bool get isPremium {
    switch (this) {
      case BirdSkin.classic:
      case BirdSkin.blue:
      case BirdSkin.redMouth:
        return false;
      case BirdSkin.golden:
      case BirdSkin.rainbow:
      case BirdSkin.ninja:
      case BirdSkin.fire:
      case BirdSkin.ice:
      case BirdSkin.electric:
      case BirdSkin.cosmic:
        return true;
    }
  }

  int get rarity {
    switch (this) {
      case BirdSkin.classic:
        return 1; // Common
      case BirdSkin.blue:
      case BirdSkin.redMouth:
        return 2; // Uncommon
      case BirdSkin.golden:
      case BirdSkin.rainbow:
        return 3; // Rare
      case BirdSkin.ninja:
        return 4; // Epic
      case BirdSkin.fire:
      case BirdSkin.ice:
        return 5; // Legendary
      case BirdSkin.electric:
      case BirdSkin.cosmic:
        return 6; // Mythic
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
      case 5:
        return 'Légendaire';
      case 6:
        return 'Mythique';
      default:
        return 'Divin';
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
      case 5:
        return 0xFFFFD700; // Gold
      case 6:
        return 0xFFE91E63; // Pink
      default:
        return 0xFF00BCD4; // Cyan
    }
  }

  List<String> get specialEffects {
    switch (this) {
      case BirdSkin.classic:
        return [];
      case BirdSkin.blue:
        return ['Particules bleues'];
      case BirdSkin.redMouth:
        return ['Éclat rouge'];
      case BirdSkin.golden:
        return ['Particules dorées', 'Éclat doré'];
      case BirdSkin.rainbow:
        return ['Traînée arc-en-ciel', 'Particules colorées'];
      case BirdSkin.ninja:
        return ['Fumée noire', 'Particules d\'ombre'];
      case BirdSkin.fire:
        return ['Flammes', 'Particules de feu', 'Traînée de feu'];
      case BirdSkin.ice:
        return ['Cristaux de glace', 'Particules gelées', 'Traînée glacée'];
      case BirdSkin.electric:
        return ['Éclairs', 'Particules électriques', 'Traînée électrique'];
      case BirdSkin.cosmic:
        return [
          'Étoiles',
          'Particules cosmiques',
          'Traînée stellaire',
          'Effet de distorsion'
        ];
    }
  }

  bool get hasSpecialEffects => specialEffects.isNotEmpty;

  int get unlockRequirement {
    switch (this) {
      case BirdSkin.classic:
        return 0;
      case BirdSkin.blue:
        return 10;
      case BirdSkin.redMouth:
        return 25;
      case BirdSkin.golden:
        return 50;
      case BirdSkin.rainbow:
        return 75;
      case BirdSkin.ninja:
        return 100;
      case BirdSkin.fire:
        return 150;
      case BirdSkin.ice:
        return 150;
      case BirdSkin.electric:
        return 200;
      case BirdSkin.cosmic:
        return 300;
    }
  }

  String get unlockDescription {
    if (unlockRequirement == 0) {
      return 'Débloqué par défaut';
    }
    return 'Atteignez ${unlockRequirement} points pour débloquer';
  }
}




