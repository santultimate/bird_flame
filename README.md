# Flappy Bird - Flutter Game

Un jeu Flappy Bird créé avec Flutter et Flame Engine.

## Description

Ce projet est une implémentation du jeu classique Flappy Bird utilisant Flutter et le moteur de jeu Flame. Le joueur contrôle un oiseau qui doit naviguer à travers des tuyaux en tapant sur l'écran pour faire voler l'oiseau.

## Fonctionnalités

- 🎮 Gameplay classique de Flappy Bird
- 🎵 Effets sonores (vol, collision, points)
- 🎨 Interface utilisateur moderne
- 📱 Compatible mobile et desktop
- 🔄 Système de reset fonctionnel
- 📊 Affichage du score en temps réel

## Corrections apportées

1. **Configuration des overlays** : Correction de la configuration des écrans de menu et de fin de partie
2. **Référence incorrecte** : Correction de `game.isHit` vers `gameRef.isHit` dans la classe Bird
3. **Positionnement de l'image** : Amélioration du positionnement de l'image de message dans le menu principal
4. **Système de reset** : Ajout d'une méthode `reset()` complète dans la classe de jeu
5. **Gravité et physique** : Correction des valeurs de gravité et de la logique de vol
6. **Assets** : Correction de la faute de frappe dans le nom de l'asset background
7. **Imports** : Nettoyage des imports inutilisés

## Installation

1. Assurez-vous d'avoir Flutter installé sur votre système
2. Clonez ce repository
3. Exécutez `flutter pub get` pour installer les dépendances
4. Lancez le projet avec `flutter run`

## Contrôles

- **Tap/Click** : Faire voler l'oiseau
- **Menu principal** : Tap pour commencer le jeu
- **Écran de fin** : Bouton "Restart" pour recommencer

## Dépendances

- `flutter`: SDK Flutter
- `flame`: Moteur de jeu 2D
- `flame_audio`: Gestion audio pour Flame
- `cupertino_icons`: Icônes iOS

## Structure du projet

```
lib/
├── components/          # Composants du jeu (oiseau, tuyaux, sol, etc.)
├── game/               # Logique du jeu et configuration
├── screens/            # Écrans de l'interface utilisateur
└── main.dart           # Point d'entrée de l'application
```

## Crédits

**Développeur :** Yacouba SANTARA

Ce projet est basé sur le jeu original Flappy Bird et utilise le moteur de jeu Flame pour Flutter.

## Contact

Pour toute question ou suggestion concernant ce projet, n'hésitez pas à me contacter.
