import 'package:flutter/material.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/services/theme_assets_manager.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/components/background.dart';
import 'package:bird_flame/app/app_nav.dart';

class ThemesScreen extends StatefulWidget {
  final FlutyBirdGame? game;

  const ThemesScreen({super.key, this.game});

  static const String id = 'themesScreen';

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  late PlayerData playerData;
  int playerScore = 0;
  String currentTheme = ThemeAssetsManager.getCurrentTheme();

  @override
  void initState() {
    super.initState();
    playerData = PlayerData();
    _loadPlayerData();
  }

  Future<void> _loadPlayerData() async {
    await playerData.loadData();
    if (mounted) {
      setState(() {
        playerScore = playerData.getBestScore();
        currentTheme = ThemeAssetsManager.getCurrentTheme();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => AppNav.close(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Thèmes',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Game',
                      ),
                    ),
                  ),
                  const SizedBox(width: 50),
                ],
              ),
            ),
            
            // Score du joueur
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    'Meilleur Score: $playerScore',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Game',
                    ),
                  ),
                ],
              ),
            ),
            
            // Liste des thèmes
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.8,
                ),
                itemCount: ThemeAssetsManager.getAllThemes().length,
                itemBuilder: (context, index) {
                  final themeId = ThemeAssetsManager.getAllThemes().keys.elementAt(index);
                  final theme = ThemeAssetsManager.getThemeAssets(themeId)!;
                  final isUnlocked = _isThemeUnlocked(themeId, playerScore);
                  final isSelected = currentTheme == themeId;
                  
                  return _buildThemeCard(themeId, theme, isUnlocked, isSelected);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard(String themeId, ThemeAssets theme, bool isUnlocked, bool isSelected) {
    return GestureDetector(
      onTap: () async {
        if (isUnlocked) {
          await ThemeAssetsManager.setTheme(themeId);
          
          setState(() {
            currentTheme = themeId;
          });
          
          // Recharger le background du jeu si une session est active
          final background =
              widget.game?.children.whereType<Background>().firstOrNull;
          if (background != null) {
            background.changeTheme();
          }
          
          // Afficher un message de confirmation
          _showThemeSelectedDialog(theme.name);
        } else {
          // Afficher les conditions de déblocage
          _showUnlockDialog(themeId, theme);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected 
                ? Colors.green 
                : isUnlocked 
                    ? Colors.white.withOpacity(0.3)
                    : Colors.red.withOpacity(0.5),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.green.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ] : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              // Image de fond
              Positioned.fill(
                child: Image.asset(
                  theme.background,
                  fit: BoxFit.cover,
                ),
              ),
              
              // Overlay pour les thèmes verrouillés
              if (!isUnlocked)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.7),
                    child: const Center(
                      child: Icon(
                        Icons.lock,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                ),
              
              // Indicateur de sélection
              if (isSelected)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              
              // Informations du thème
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        theme.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Game',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        theme.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                          fontFamily: 'Game',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!isUnlocked) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Score ${_getRequiredScore(themeId)}',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Game',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showThemeSelectedDialog(String themeName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Thème Sélectionné',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Game',
          ),
        ),
        content: Text(
          'Thème "$themeName" sélectionné !',
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Game',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'OK',
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  void _showUnlockDialog(String themeId, ThemeAssets theme) {
    final requiredScore = _getRequiredScore(themeId);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Thème Verrouillé',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Game',
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              theme.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Game',
              ),
            ),
            const SizedBox(height: 10),
            Text(
              theme.description,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontFamily: 'Game',
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Score requis: $requiredScore',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Game',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Votre score: $playerScore',
                  style: TextStyle(
                    color: playerScore >= requiredScore 
                        ? Colors.green 
                        : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Game',
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Fermer',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  // Vérifier si un thème est débloqué
  bool _isThemeUnlocked(String themeId, int playerScore) {
    final requiredScore = _getRequiredScore(themeId);
    return playerScore >= requiredScore;
  }

  // Obtenir le score requis pour un thème
  int _getRequiredScore(String themeId) {
    switch (themeId) {
      case 'classic':
        return 0; // Toujours débloqué
      case 'space':
        return 25;
      case 'forest':
        return 50;
      case 'ocean':
        return 100;
      case 'sunset':
        return 150;
      case 'city':
        return 200;
      case 'mountain':
        return 300;
      default:
        return 0;
    }
  }
}
