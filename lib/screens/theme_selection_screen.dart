import 'package:bird_flame/services/theme_assets_manager.dart';
import 'package:flutter/material.dart';
import 'package:bird_flame/app/app_nav.dart';

class ThemeSelectionScreen extends StatefulWidget {
  static const String id = 'themeSelection';

  const ThemeSelectionScreen({super.key});

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  String selectedTheme = ThemeAssetsManager.getCurrentTheme();

  @override
  void initState() {
    super.initState();
    _loadCurrentTheme();
  }

  Future<void> _loadCurrentTheme() async {
    selectedTheme = ThemeAssetsManager.getCurrentTheme();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () =>
                        AppNav.close(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Text(
                    'Sélection de Thème',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Game',
                    ),
                  ),
                  const SizedBox(width: 48), // Pour centrer le titre
                ],
              ),
            ),

            // Thème actuel
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Thème Actuel',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ThemeAssetsManager.getThemeName(selectedTheme),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ThemeAssetsManager.getThemeDescription(selectedTheme),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Liste des thèmes
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: ThemeAssetsManager.getAllThemes().length,
                itemBuilder: (context, index) {
                  final themeId =
                      ThemeAssetsManager.getAllThemes().keys.elementAt(index);
                  final theme = ThemeAssetsManager.getThemeAssets(themeId)!;
                  final isSelected = themeId == selectedTheme;

                  return _buildThemeCard(themeId, theme, isSelected);
                },
              ),
            ),

            // Bouton d'application
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _applyTheme,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Appliquer le Thème',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard(String themeId, ThemeAssets theme, bool isSelected) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? Colors.amber.withOpacity(0.2) : Colors.grey[800],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Colors.amber : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () => _selectTheme(themeId),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icône du thème
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getThemeIcon(themeId),
                  color: Colors.white,
                  size: 30,
                ),
              ),

              const SizedBox(width: 16),

              // Informations du thème
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      theme.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      theme.description,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // Indicateur de sélection
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: Colors.amber,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getThemeIcon(String themeId) {
    switch (themeId) {
      case 'classic':
        return Icons.pets;
      case 'space':
        return Icons.rocket_launch;
      case 'forest':
        return Icons.park;
      case 'ocean':
        return Icons.waves;
      case 'sunset':
        return Icons.wb_sunny;
      case 'city':
        return Icons.location_city;
      case 'mountain':
        return Icons.landscape;
      default:
        return Icons.palette;
    }
  }

  void _selectTheme(String themeId) {
    setState(() {
      selectedTheme = themeId;
    });
  }

  Future<void> _applyTheme() async {
    try {
      await ThemeAssetsManager.setTheme(selectedTheme);

      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Thème "${ThemeAssetsManager.getThemeName(selectedTheme)}" appliqué avec succès !',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      // Retourner au menu principal
      AppNav.close(context);
    } catch (e) {
      // Afficher un message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'application du thème: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}




