# Guide des Nouveaux Assets - Bird Flame

## 🎨 Nouveaux Thèmes Disponibles

### 1. **Thème Classique** (`classic`)
- **Background**: `background.png` - Le thème original du jeu
- **Tuyaux**: `pipe.png` et `pipe_rotated.png` - Tuyaux verts classiques
- **Sol**: `ground.png` - Sol marron traditionnel
- **Nuages**: `clouds.png` - Nuages blancs classiques

### 2. **Thème Espace** (`space`)
- **Background**: `bg7_space.png` - Fond spatial avec étoiles et planètes
- **Tuyaux**: `pipe_space.png` - Tuyaux métalliques futuristes
- **Sol**: `ground_space.png` - Sol métallique avec grilles
- **Nuages**: `clouds_space.png` - Astéroïdes et débris spatiaux

### 3. **Thème Forêt** (`forest`)
- **Background**: `bg8_forest.png` - Forêt magique avec arbres
- **Tuyaux**: `pipe_forest.png` - Troncs d'arbres avec écorce
- **Sol**: `ground_forest.png` - Herbe et terre forestière
- **Nuages**: `clouds_forest.png` - Feuilles volantes et pollen

### 4. **Thème Océan** (`ocean`)
- **Background**: `bg9_ocean.png` - Fond sous-marin avec coraux
- **Tuyaux**: `pipe_ocean.png` - Coraux et formations marines
- **Sol**: `ground_ocean.png` - Sable et coquillages
- **Nuages**: `clouds_ocean.png` - Bulles et écume

### 5. **Thème Coucher de Soleil** (`sunset`)
- **Background**: `bg10_sunset.png` - Coucher de soleil avec couleurs chaudes
- **Tuyaux**: `pipe.png` et `pipe_rotated.png` - Tuyaux classiques
- **Sol**: `ground.png` - Sol classique
- **Nuages**: `clouds.png` - Nuages classiques

### 6. **Thème Ville** (`city`)
- **Background**: `bg11_city.png` - Métropole avec gratte-ciels
- **Tuyaux**: `pipe.png` et `pipe_rotated.png` - Tuyaux classiques
- **Sol**: `ground.png` - Sol classique
- **Nuages**: `clouds.png` - Nuages classiques

### 7. **Thème Montagne** (`mountain`)
- **Background**: `bg12_mountain.png` - Montagnes enneigées
- **Tuyaux**: `pipe.png` et `pipe_rotated.png` - Tuyaux classiques
- **Sol**: `ground.png` - Sol classique
- **Nuages**: `clouds.png` - Nuages classiques

## 🛠️ Utilisation Technique

### Gestionnaire de Thèmes
```dart
import 'package:bird_flame/services/theme_assets_manager.dart';

// Obtenir le thème actuel
String currentTheme = ThemeAssetsManager.getCurrentTheme();

// Changer de thème
await ThemeAssetsManager.setTheme('space');

// Obtenir les assets d'un thème
ThemeAssets? theme = ThemeAssetsManager.getThemeAssets('forest');

// Précharger tous les thèmes
await ThemeAssetsManager.preloadAllThemes();
```

### Structure des Assets
Chaque thème contient :
- **Background** : Image de fond (800x600px recommandé)
- **Pipe** : Tuyau normal (52x320px)
- **Pipe Rotated** : Tuyau inversé (52x320px)
- **Ground** : Sol (336x112px)
- **Clouds** : Nuages (92x27px)

## 📱 Interface Utilisateur

### Écran de Sélection de Thèmes
- **Accès** : Menu principal → Bouton "THÈMES"
- **Fonctionnalités** :
  - Aperçu de tous les thèmes disponibles
  - Description de chaque thème
  - Sélection visuelle avec indicateurs
  - Application immédiate du thème choisi

### Navigation
1. Ouvrir le menu principal
2. Cliquer sur "THÈMES"
3. Sélectionner le thème désiré
4. Cliquer sur "Appliquer le Thème"
5. Le thème est immédiatement appliqué

## 🎯 Recommandations

### Pour les Développeurs
- Utiliser `ThemeAssetsManager.preloadAllThemes()` au démarrage pour de meilleures performances
- Vérifier l'existence d'un thème avec `ThemeAssetsManager.hasTheme()`
- Gérer les erreurs de chargement d'assets

### Pour les Artistes
- Maintenir les dimensions recommandées pour chaque type d'asset
- Utiliser des couleurs cohérentes dans chaque thème
- Optimiser les fichiers PNG pour de meilleures performances
- Tester la visibilité des tuyaux sur chaque background

## 🔧 Ajout de Nouveaux Thèmes

Pour ajouter un nouveau thème :

1. **Créer les assets** dans `assets/images/`
2. **Ajouter le thème** dans `ThemeAssetsManager.themes`
3. **Tester** la compatibilité avec le jeu
4. **Mettre à jour** la documentation

Exemple :
```dart
'new_theme': ThemeAssets(
  name: 'Nouveau Thème',
  background: 'assets/images/bg_new.png',
  pipe: 'assets/images/pipe_new.png',
  pipeRotated: 'assets/images/pipe_new.png',
  ground: 'assets/images/ground_new.png',
  clouds: 'assets/images/clouds_new.png',
  description: 'Description du nouveau thème',
),
```

## 📊 Statistiques des Assets

- **Total des thèmes** : 7
- **Assets par thème** : 5 (background, pipe, pipe_rotated, ground, clouds)
- **Total des assets** : 35
- **Formats supportés** : PNG (recommandé)
- **Taille moyenne** : Variable selon la complexité

## 🚀 Performance

- **Préchargement** : Tous les assets sont préchargés au démarrage
- **Mémoire** : Gestion optimisée avec Flame.images
- **Chargement** : Assets chargés à la demande si nécessaire
- **Cache** : Flame gère automatiquement le cache des images




