import 'package:bird_flame/game/assest.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  static const String _themeKey = 'selected_theme';
  
  // Liste des thèmes disponibles
  static const List<GameTheme> themes = [
    GameTheme(
      id: 'default',
      name: 'Classique',
      background: Assets.background,
      backgroundAsset: 'assets/images/background.png',
      description: 'Le thème original du jeu',
      unlocked: true,
    ),
    GameTheme(
      id: 'nature',
      name: 'Nature',
      background: Assets.bg1,
      backgroundAsset: 'assets/images/bg1.png',
      description: 'Un environnement naturel paisible',
      unlocked: true,
    ),
    GameTheme(
      id: 'city',
      name: 'Ville',
      background: Assets.bg2,
      backgroundAsset: 'assets/images/bg2.jpg',
      description: 'Un paysage urbain moderne',
      unlocked: false,
      requiredScore: 100,
    ),
    GameTheme(
      id: 'space',
      name: 'Espace',
      background: Assets.bg3,
      backgroundAsset: 'assets/images/bg3.jpg',
      description: 'Un voyage dans l\'espace',
      unlocked: false,
      requiredScore: 500,
    ),
  ];
  
  static String _currentThemeId = 'default';
  
  // Initialiser le thème manager
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentThemeId = prefs.getString(_themeKey) ?? 'default';
    } catch (e) {
      print('Erreur lors de l\'initialisation du thème: $e');
    }
  }
  
  // Obtenir le thème actuel
  static GameTheme get currentTheme {
    return themes.firstWhere((theme) => theme.id == _currentThemeId);
  }
  
  // Obtenir le thème par ID
  static GameTheme getThemeById(String id) {
    return themes.firstWhere((theme) => theme.id == id);
  }
  
  // Changer de thème
  static Future<void> setTheme(String themeId) async {
    if (themes.any((theme) => theme.id == themeId)) {
      _currentThemeId = themeId;
      
      // Sauvegarder dans les préférences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_themeKey, themeId);
      } catch (e) {
        print('Erreur lors de la sauvegarde du thème: $e');
      }
    }
  }
  
  // Vérifier si un thème est débloqué
  static bool isThemeUnlocked(String themeId, int playerScore) {
    final theme = getThemeById(themeId);
    if (theme.unlocked) return true;
    if (theme.requiredScore != null) {
      return playerScore >= theme.requiredScore!;
    }
    return false;
  }
  
  // Obtenir tous les thèmes débloqués
  static List<GameTheme> getUnlockedThemes(int playerScore) {
    return themes.where((theme) => isThemeUnlocked(theme.id, playerScore)).toList();
  }
  
  // Obtenir le thème actuel
  static String get currentThemeId => _currentThemeId;
}

class GameTheme {
  final String id;
  final String name;
  final String background;
  final String backgroundAsset;
  final String description;
  final bool unlocked;
  final int? requiredScore;
  
  const GameTheme({
    required this.id,
    required this.name,
    required this.background,
    required this.backgroundAsset,
    required this.description,
    this.unlocked = false,
    this.requiredScore,
  });
}
