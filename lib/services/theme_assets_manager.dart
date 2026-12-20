import 'package:flame/flame.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeAssetsManager {
  static const String _selectedThemeKey = 'selected_theme';

  // Thèmes disponibles
  static const Map<String, ThemeAssets> themes = {
    'classic': ThemeAssets(
      name: 'Classique',
      background: 'assets/images/background.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Thème classique du jeu original',
    ),
    'space': ThemeAssets(
      name: 'Espace',
      background: 'assets/images/bg7_space.png',
      pipe: 'assets/images/pipe_space.png',
      pipeRotated: 'assets/images/pipe_space.png',
      ground: 'assets/images/ground_space.png',
      clouds: 'assets/images/clouds_space.png',
      description: 'Voyage dans l\'espace avec des colonnes futuristes',
    ),
    'forest': ThemeAssets(
      name: 'Forêt',
      background: 'assets/images/bg8_forest.png',
      pipe: 'assets/images/pipe_forest.png',
      pipeRotated: 'assets/images/pipe_forest.png',
      ground: 'assets/images/ground_forest.png',
      clouds: 'assets/images/clouds_forest.png',
      description: 'Aventure dans une forêt magique',
    ),
    'ocean': ThemeAssets(
      name: 'Océan',
      background: 'assets/images/bg9_ocean.png',
      pipe: 'assets/images/pipe_ocean.png',
      pipeRotated: 'assets/images/pipe_ocean.png',
      ground: 'assets/images/ground_ocean.png',
      clouds: 'assets/images/clouds_ocean.png',
      description: 'Plongée sous-marine avec des coraux',
    ),
    'sunset': ThemeAssets(
      name: 'Coucher de Soleil',
      background: 'assets/images/bg10_sunset.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Vol au coucher du soleil',
    ),
    'city': ThemeAssets(
      name: 'Ville',
      background: 'assets/images/bg11_city.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Survol d\'une métropole moderne',
    ),
    'mountain': ThemeAssets(
      name: 'Montagne',
      background:
          'assets/images/background.png', // Image de remplacement temporaire
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Vol entre les sommets enneigés',
    ),
    'flames1': ThemeAssets(
      name: 'Flammes Rouge',
      background: 'assets/images/bg1.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Vol dans les flammes ardentes',
    ),
    'flames2': ThemeAssets(
      name: 'Flammes Orange',
      background: 'assets/images/bg2.jpg',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Aventure dans un brasier intense',
    ),
    'flames3': ThemeAssets(
      name: 'Flammes Jaune',
      background: 'assets/images/bg3.jpg',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Vol à travers les flammes dorées',
    ),
    'desert': ThemeAssets(
      name: 'Désert',
      background: 'assets/images/bg4.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Survol des dunes de sable chaud',
    ),
    'ice': ThemeAssets(
      name: 'Glace',
      background: 'assets/images/bg5.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Vol dans un monde de glace éternelle',
    ),
    'water': ThemeAssets(
      name: 'Eau',
      background: 'assets/images/bg6.png',
      pipe: 'assets/images/pipe.png',
      pipeRotated: 'assets/images/pipe_rotated.png',
      ground: 'assets/images/ground.png',
      clouds: 'assets/images/clouds.png',
      description: 'Plongée dans les profondeurs aquatiques',
    ),
  };

  static String _selectedTheme = 'classic';

  // Initialiser le gestionnaire
  static Future<void> initialize() async {
    // Charger le thème sélectionné depuis les préférences
    final prefs = await SharedPreferences.getInstance();
    _selectedTheme = prefs.getString(_selectedThemeKey) ?? 'classic';
    print('ThemeAssetsManager initialisé avec le thème: $_selectedTheme');
  }

  // Obtenir le thème actuel
  static String getCurrentTheme() => _selectedTheme;

  // Changer de thème
  static Future<void> setTheme(String themeId) async {
    if (themes.containsKey(themeId)) {
      _selectedTheme = themeId;

      // Sauvegarder le thème sélectionné
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedThemeKey, themeId);

      print('Thème changé vers: $themeId');
    }
  }

  // Obtenir les assets du thème actuel
  static ThemeAssets getCurrentThemeAssets() {
    return themes[_selectedTheme] ?? themes['classic']!;
  }

  // Obtenir les assets d'un thème spécifique
  static ThemeAssets? getThemeAssets(String themeId) {
    return themes[themeId];
  }

  // Obtenir tous les thèmes disponibles
  static Map<String, ThemeAssets> getAllThemes() {
    return Map.from(themes);
  }

  // Vérifier si un thème existe
  static bool hasTheme(String themeId) {
    return themes.containsKey(themeId);
  }

  // Obtenir le nom du thème
  static String getThemeName(String themeId) {
    return themes[themeId]?.name ?? 'Inconnu';
  }

  // Obtenir la description du thème
  static String getThemeDescription(String themeId) {
    return themes[themeId]?.description ?? 'Description non disponible';
  }

  // Précharger tous les assets d'un thème
  static Future<void> preloadThemeAssets(String themeId) async {
    final theme = themes[themeId];
    if (theme != null) {
      try {
        await Flame.images.load(theme.background);
        await Flame.images.load(theme.pipe);
        await Flame.images.load(theme.pipeRotated);
        await Flame.images.load(theme.ground);
        await Flame.images.load(theme.clouds);
        print('Assets du thème $themeId préchargés avec succès');
      } catch (e) {
        print('Erreur lors du préchargement du thème $themeId: $e');
      }
    }
  }

  // Précharger tous les thèmes
  static Future<void> preloadAllThemes() async {
    for (final themeId in themes.keys) {
      await preloadThemeAssets(themeId);
    }
    print('Tous les thèmes ont été préchargés');
  }
}

class ThemeAssets {
  final String name;
  final String background;
  final String pipe;
  final String pipeRotated;
  final String ground;
  final String clouds;
  final String description;

  const ThemeAssets({
    required this.name,
    required this.background,
    required this.pipe,
    required this.pipeRotated,
    required this.ground,
    required this.clouds,
    required this.description,
  });

  @override
  String toString() {
    return 'ThemeAssets(name: $name, background: $background, pipe: $pipe, ground: $ground, clouds: $clouds)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThemeAssets &&
        other.name == name &&
        other.background == background &&
        other.pipe == pipe &&
        other.pipeRotated == pipeRotated &&
        other.ground == ground &&
        other.clouds == clouds;
  }

  @override
  int get hashCode {
    return name.hashCode ^
        background.hashCode ^
        pipe.hashCode ^
        pipeRotated.hashCode ^
        ground.hashCode ^
        clouds.hashCode;
  }
}
