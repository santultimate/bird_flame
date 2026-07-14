import 'dart:async';

import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/services/theme_assets_manager.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';

class Background extends PositionComponent with HasGameRef<FlutyBirdGame> {
  late SpriteComponent background1;
  late SpriteComponent background2;

  Background();

  @override
  Future<void> onLoad() async {
    await _loadBackgrounds();
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Déplacer les backgrounds selon la vitesse de jeu (plus lent pour effet parallaxe)
    final settings = DifficultyManager.getGameSettings();
    final scrollSpeed = settings['gameSpeed']! *
        0.3; // 30% de la vitesse des tuyaux pour l'effet parallaxe

    background1.position.x -= scrollSpeed * dt;
    background2.position.x -= scrollSpeed * dt;

    // Réinitialiser la position du premier background
    if (background1.position.x <= -background1.size.x) {
      background1.position.x = background2.position.x + background2.size.x;
    }

    // Réinitialiser la position du deuxième background
    if (background2.position.x <= -background2.size.x) {
      background2.position.x = background1.position.x + background1.size.x;
    }
  }

  Future<void> _loadBackgrounds() async {
    // Utiliser le thème actuel
    final currentTheme = ThemeAssetsManager.getCurrentThemeAssets();
    // Extraire le nom du fichier du chemin complet
    final backgroundPath =
        currentTheme.background.replaceAll('assets/images/', '');
    final backgroundImage = await Flame.images.load(backgroundPath);
    final backgroundSprite = Sprite(backgroundImage);

    // Créer deux instances du background pour un défilement continu
    background1 = SpriteComponent(
      sprite: backgroundSprite,
      size: gameRef.size,
      position: Vector2.zero(),
    );

    background2 = SpriteComponent(
      sprite: backgroundSprite,
      size: gameRef.size,
      position: Vector2(
          gameRef.size.x, 0), // Positionner le deuxième à droite du premier
    );

    // Ajouter les deux backgrounds au composant
    addAll([background1, background2]);
  }

  // Méthode pour changer le thème
  Future<void> changeTheme() async {
    // Supprimer les anciens backgrounds
    removeAll([background1, background2]);

    // Recharger avec le nouveau thème
    await _loadBackgrounds();
  }
}
