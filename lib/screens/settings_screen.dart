import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:bird_flame/game/audio_manager.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/onboarding_service.dart';
import 'package:bird_flame/services/vibration_manager.dart';
import 'package:bird_flame/app/app_nav.dart';

class SettingsScreen extends StatefulWidget {

  const SettingsScreen({super.key});

  static const String id = 'settingsScreen';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundEnabled = true;
  bool musicEnabled = true;
  bool vibrationEnabled = true;
  bool adsEnabled = true;
  bool reduceMotion = false;
  double soundVolume = 0.8;
  double musicVolume = 0.6;
  DifficultyLevel difficulty = DifficultyLevel.normal;
  bool autoSave = true;
  bool showFPS = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    // Charger les paramètres audio
    soundEnabled = AudioManager.isEnabled;
    soundVolume = AudioManager.volume;

    // Charger les paramètres de vibration
    vibrationEnabled = VibrationManager.isEnabled;

    // Charger les paramètres de publicités
    adsEnabled = AdManager.isEnabled;

    // Charger la difficulté
    difficulty = DifficultyManager.currentDifficulty;

    reduceMotion = OnboardingService.reduceMotion;
  }

  void _saveSettings() {
    // Sauvegarder les paramètres audio
    AudioManager.setEnabled(soundEnabled);
    AudioManager.setVolume(soundVolume);

    // Sauvegarder les paramètres de vibration
    VibrationManager.setVibrationEnabled(vibrationEnabled);

    // Sauvegarder les paramètres de publicités
    AdManager.setAdsEnabled(adsEnabled);

    // Sauvegarder la difficulté
    DifficultyManager.setDifficulty(difficulty);

    OnboardingService.setReduceMotion(reduceMotion);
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
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 30),
                    onPressed: () =>
                        AppNav.close(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Paramètres',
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

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section Audio
                    _buildSectionHeader('Audio', Icons.volume_up),
                    _buildSwitchTile(
                        'Son', 'Activer les effets sonores', soundEnabled,
                        (value) {
                      setState(() {
                        soundEnabled = value;
                      });
                      _saveSettings();
                    }),
                    _buildSwitchTile(
                        'Musique', 'Activer la musique de fond', musicEnabled,
                        (value) {
                      setState(() {
                        musicEnabled = value;
                      });
                      _saveSettings();
                    }),
                    _buildSliderTile('Volume Son', soundVolume, (value) {
                      setState(() {
                        soundVolume = value;
                      });
                      _saveSettings();
                    }),

                    const SizedBox(height: 30),

                    // Section Vibration
                    _buildSectionHeader('Vibration', Icons.vibration),
                    _buildSwitchTile(
                        'Vibration',
                        'Activer les vibrations tactiles',
                        vibrationEnabled, (value) {
                      setState(() {
                        vibrationEnabled = value;
                      });
                      _saveSettings();
                    }),

                    const SizedBox(height: 30),

                    // Section Publicités
                    _buildSectionHeader('Publicités', Icons.ads_click),
                    _buildSwitchTile(
                        'Publicités', 'Afficher les publicités', adsEnabled,
                        (value) {
                      setState(() {
                        adsEnabled = value;
                      });
                      _saveSettings();
                    }),
                    _buildSliderTile('Volume Musique', musicVolume, (value) {
                      setState(() {
                        musicVolume = value;
                      });
                      _saveSettings();
                    }),

                    const SizedBox(height: 30),

                    // Section Jeu
                    _buildSectionHeader('Jeu', Icons.games),
                    _buildDifficultyDropdown(),
                    _buildSwitchTile(
                        'Vibration', 'Activer les vibrations', vibrationEnabled,
                        (value) {
                      setState(() {
                        vibrationEnabled = value;
                      });
                      _saveSettings();
                    }),
                    _buildSwitchTile(
                      'Réduire les animations',
                      'Moins de shake / particules (accessibilité)',
                      reduceMotion,
                      (value) {
                        setState(() {
                          reduceMotion = value;
                        });
                        _saveSettings();
                      },
                    ),
                    _buildSwitchTile('Sauvegarde Auto',
                        'Sauvegarder automatiquement', autoSave, (value) {
                      setState(() {
                        autoSave = value;
                      });
                      _saveSettings();
                    }),
                    _buildSwitchTile(
                        'Afficher FPS', 'Afficher le taux de FPS', showFPS,
                        (value) {
                      setState(() {
                        showFPS = value;
                      });
                      _saveSettings();
                    }),

                    const SizedBox(height: 30),

                    // Section Données
                    _buildSectionHeader('Données', Icons.storage),
                    _buildActionTile('Réinitialiser les Scores',
                        'Supprimer tous les scores', Icons.delete_forever, () {
                      _showResetDialog();
                    }),
                    _buildActionTile(
                        'Réinitialiser les Paramètres',
                        'Remettre les paramètres par défaut',
                        Icons.restore, () {
                      _showResetSettingsDialog();
                    }),

                    const SizedBox(height: 30),

                    // Section À propos
                    _buildSectionHeader('À propos', Icons.info),
                    _buildInfoTile('Version', '1.0.0'),
                    _buildInfoTile('Développeur', 'Yacouba SANTARA'),
                    _buildActionTile(
                        'Politique de Confidentialité',
                        'Lire la politique de confidentialité',
                        Icons.privacy_tip, () {
                      launchUrl(
                        Uri.parse(
                            'https://santultimate.github.io/bird-flame-privacy/'),
                        mode: LaunchMode.externalApplication,
                      );
                    }),
                    _buildActionTile(
                        'Choix publicitaires',
                        'Modifier votre consentement (RGPD)',
                        Icons.ads_click,
                        AdManager.showPrivacyOptions),
                    _buildActionTile(
                        'Conditions d\'Utilisation',
                        'Lire les conditions d\'utilisation',
                        Icons.description, () {
                      // TODO: Ouvrir les conditions d'utilisation
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Game',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Game',
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontFamily: 'Game',
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue,
            activeTrackColor: Colors.blue.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile(
      String title, double value, Function(double) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Game',
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  color: Colors.blue,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Slider(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue,
            inactiveColor: Colors.white.withOpacity(0.3),
            min: 0.0,
            max: 1.0,
            divisions: 10,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.orange, size: 20),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Game',
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontFamily: 'Game',
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Game',
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontFamily: 'Game',
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Réinitialiser les Scores',
          style: TextStyle(color: Colors.white, fontFamily: 'Game'),
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer tous les scores ? Cette action ne peut pas être annulée.',
          style: TextStyle(color: Colors.white70, fontFamily: 'Game'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              final playerData = PlayerData();
              await playerData.resetAllData();
              Navigator.of(context).pop();

              // Afficher un message de confirmation
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tous les scores ont été supprimés'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyDropdown() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed,
                  color:
                      Color(DifficultyManager.getDifficultyColor(difficulty)),
                  size: 24),
              const SizedBox(width: 12),
              const Text(
                'Difficulté',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            DifficultyManager.getDifficultyName(difficulty),
            style: TextStyle(
              color: Color(DifficultyManager.getDifficultyColor(difficulty)),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DifficultyManager.getDifficultyDescription(difficulty),
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: DifficultyLevel.values.map((level) {
              final isSelected = difficulty == level;
              final isUnlocked = DifficultyManager.isDifficultyUnlocked(level);

              return GestureDetector(
                onTap: isUnlocked
                    ? () {
                        setState(() {
                          difficulty = level;
                        });
                        DifficultyManager.setDifficulty(level);
                      }
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Color(DifficultyManager.getDifficultyColor(level))
                        : Colors.grey[700],
                    borderRadius: BorderRadius.circular(20),
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 2)
                        : null,
                  ),
                  child: Text(
                    DifficultyManager.getDifficultyName(level),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[400],
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showResetSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Réinitialiser les Paramètres',
          style: TextStyle(color: Colors.white, fontFamily: 'Game'),
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir remettre tous les paramètres par défaut ?',
          style: TextStyle(color: Colors.white70, fontFamily: 'Game'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                soundEnabled = true;
                musicEnabled = true;
                vibrationEnabled = true;
                soundVolume = 0.8;
                musicVolume = 0.6;
                difficulty = DifficultyLevel.normal;
                autoSave = true;
                showFPS = false;
              });
              _saveSettings();
              Navigator.of(context).pop();
            },
            child: const Text('Réinitialiser',
                style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }
}
