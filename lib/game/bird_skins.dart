import 'package:shared_preferences/shared_preferences.dart';

enum BirdSkin {
  classic,    // Oiseau classique (rouge)
  blue,       // Oiseau bleu
  redMouth,   // Oiseau à bec rouge
  golden,     // Oiseau doré (premium)
  rainbow,    // Oiseau arc-en-ciel (premium)
  ninja,      // Oiseau ninja (premium)
}

class BirdSkinManager {
  static const String _selectedSkinKey = 'selected_bird_skin';
  static const String _unlockedSkinsKey = 'unlocked_bird_skins';
  static BirdSkin _selectedSkin = BirdSkin.classic;
  static Set<BirdSkin> _unlockedSkins = {BirdSkin.classic};
  static bool _isInitialized = false;

  // Initialiser le gestionnaire de skins
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Charger le skin sélectionné
      final skinIndex = prefs.getInt(_selectedSkinKey) ?? 0;
      _selectedSkin = BirdSkin.values[skinIndex];
      
      // Charger les skins débloqués
      final unlockedIndices = prefs.getStringList(_unlockedSkinsKey) ?? ['0'];
      _unlockedSkins = unlockedIndices
          .map((index) => BirdSkin.values[int.parse(index)])
          .toSet();
      
      _isInitialized = true;
      print('BirdSkinManager initialisé avec succès: ${_selectedSkin.name}');
    } catch (e) {
      print('Erreur lors de l\'initialisation de BirdSkinManager: $e');
      _selectedSkin = BirdSkin.classic;
      _unlockedSkins = {BirdSkin.classic};
    }
  }

  // Obtenir le skin actuellement sélectionné
  static BirdSkin get selectedSkin => _selectedSkin;

  // Obtenir tous les skins débloqués
  static Set<BirdSkin> get unlockedSkins => Set.from(_unlockedSkins);

  // Définir le skin sélectionné
  static Future<void> setSelectedSkin(BirdSkin skin) async {
    if (!_unlockedSkins.contains(skin)) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_selectedSkinKey, skin.index);
      _selectedSkin = skin;
      print('Skin d\'oiseau changé vers: ${skin.name}');
    } catch (e) {
      print('Erreur lors du changement de skin: $e');
    }
  }

  // Débloquer un skin
  static Future<void> unlockSkin(BirdSkin skin) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _unlockedSkins.add(skin);
      
      final unlockedIndices = _unlockedSkins
          .map((skin) => skin.index.toString())
          .toList();
      await prefs.setStringList(_unlockedSkinsKey, unlockedIndices);
      
      print('Skin débloqué: ${skin.name}');
    } catch (e) {
      print('Erreur lors du déblocage du skin: $e');
    }
  }

  // Vérifier si un skin est débloqué
  static bool isSkinUnlocked(BirdSkin skin) {
    return _unlockedSkins.contains(skin);
  }

  // Obtenir les informations d'un skin
  static BirdSkinInfo getSkinInfo(BirdSkin skin) {
    switch (skin) {
      case BirdSkin.classic:
        return BirdSkinInfo(
          name: 'Classique',
          description: 'L\'oiseau original du jeu',
          price: 0,
          isPremium: false,
          color: 0xFFFF5722, // Rouge
          imagePrefix: 'bird',
        );
      
      case BirdSkin.blue:
        return BirdSkinInfo(
          name: 'Bleu',
          description: 'Un oiseau bleu élégant',
          price: 100,
          isPremium: false,
          color: 0xFF2196F3, // Bleu
          imagePrefix: 'blue_bird',
        );
      
      case BirdSkin.redMouth:
        return BirdSkinInfo(
          name: 'Bec Rouge',
          description: 'Un oiseau avec un bec rouge distinctif',
          price: 200,
          isPremium: false,
          color: 0xFFE91E63, // Rose
          imagePrefix: 'red-mouth_bird',
        );
      
      case BirdSkin.golden:
        return BirdSkinInfo(
          name: 'Doré',
          description: 'Un oiseau doré rare et précieux',
          price: 500,
          isPremium: true,
          color: 0xFFFFD700, // Doré
          imagePrefix: 'golden_bird',
        );
      
      case BirdSkin.rainbow:
        return BirdSkinInfo(
          name: 'Arc-en-ciel',
          description: 'Un oiseau coloré et magique',
          price: 1000,
          isPremium: true,
          color: 0xFF9C27B0, // Violet
          imagePrefix: 'rainbow_bird',
        );
      
      case BirdSkin.ninja:
        return BirdSkinInfo(
          name: 'Ninja',
          description: 'Un oiseau ninja furtif',
          price: 1500,
          isPremium: true,
          color: 0xFF424242, // Gris foncé
          imagePrefix: 'ninja_bird',
        );
    }
  }

  // Obtenir tous les skins avec leurs informations
  static List<BirdSkinInfo> getAllSkinsInfo() {
    return BirdSkin.values.map((skin) => getSkinInfo(skin)).toList();
  }

  // Débloquer tous les skins (pour les tests)
  static Future<void> unlockAllSkins() async {
    for (final skin in BirdSkin.values) {
      await unlockSkin(skin);
    }
    print('Tous les skins ont été débloqués');
  }
}

class BirdSkinInfo {
  final String name;
  final String description;
  final int price;
  final bool isPremium;
  final int color;
  final String imagePrefix;

  BirdSkinInfo({
    required this.name,
    required this.description,
    required this.price,
    required this.isPremium,
    required this.color,
    required this.imagePrefix,
  });

  // Obtenir le nom des images pour ce skin
  String get midFlapImage => '${imagePrefix}_midflap.png';
  String get upFlapImage => '${imagePrefix}_upflap.png';
  String get downFlapImage => '${imagePrefix}_downflap.png';
}





