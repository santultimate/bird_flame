import 'dart:async';

import 'package:bird_flame/game/assest.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flame/parallax.dart';

class Clouds extends ParallaxComponent<FlutyBirdGame>
    with HasGameRef<FlutyBirdGame> {
  Clouds();

  @override
  FutureOr<void> onLoad() async {
    final clouds = await Flame.images.load(Assets.clouds);

    // Positionner les nuages juste en dessous du score (environ 80 pixels du haut)
    position = Vector2(0, 80); // Position en haut, sous le score

    // Créer un parallax pour les nuages avec défilement très lent
    parallax = Parallax([
      ParallaxLayer(
        ParallaxImage(clouds, fill: LayerFill.none), // Garder le format de base
        velocityMultiplier:
            Vector2(0.1, 0.0), // Très lent pour l'effet de profondeur
      )
    ]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Utiliser une vitesse très réduite pour les nuages (effet de profondeur)
    final settings = DifficultyManager.getGameSettings();
    final speedMultiplier = PowerUpManager.getGameSpeedMultiplier();
    parallax?.baseVelocity.x =
        settings['gameSpeed']! * 0.1 * speedMultiplier; // 10% de la vitesse
  }
}
