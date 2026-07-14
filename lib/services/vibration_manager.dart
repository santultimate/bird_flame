import 'package:vibration/vibration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VibrationManager {
  static const String _vibrationKey = 'vibration_enabled';
  static bool _vibrationEnabled = true;
  static bool _isInitialized = false;
  static bool _hasVibrator = false;

  // Initialiser le gestionnaire de vibration
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      _vibrationEnabled = prefs.getBool(_vibrationKey) ?? true;

      // Vérifier si l'appareil supporte la vibration
      _hasVibrator = await Vibration.hasVibrator();

      _isInitialized = true;
      print('VibrationManager initialisé avec succès: $_vibrationEnabled');
    } catch (e) {
      print('Erreur lors de l\'initialisation de VibrationManager: $e');
      _vibrationEnabled = true;
    }
  }

  // Obtenir l'état de la vibration
  static bool get isEnabled => _vibrationEnabled && _hasVibrator;

  // Activer/désactiver la vibration
  static Future<void> setVibrationEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_vibrationKey, enabled);
      _vibrationEnabled = enabled;
      print('Vibration ${enabled ? 'activée' : 'désactivée'}');
    } catch (e) {
      print('Erreur lors du changement de vibration: $e');
    }
  }

  // Vibration courte pour les actions légères (tap, vol de l'oiseau)
  static Future<void> lightVibration() async {
    if (!isEnabled) return;

    try {
      await Vibration.vibrate(duration: 50); // 50ms
    } catch (e) {
      print('Erreur vibration légère: $e');
    }
  }

  // Vibration moyenne pour les points marqués
  static Future<void> mediumVibration() async {
    if (!isEnabled) return;

    try {
      await Vibration.vibrate(duration: 100); // 100ms
    } catch (e) {
      print('Erreur vibration moyenne: $e');
    }
  }

  // Vibration forte pour les collisions/game over
  static Future<void> strongVibration() async {
    if (!isEnabled) return;

    try {
      await Vibration.vibrate(duration: 300); // 300ms
    } catch (e) {
      print('Erreur vibration forte: $e');
    }
  }

  // Vibration pattern pour les succès spéciaux
  static Future<void> successVibration() async {
    if (!isEnabled) return;

    try {
      // Pattern: court-pause-court-pause-long
      await Vibration.vibrate(
        pattern: [0, 100, 50, 100, 50, 200],
      );
    } catch (e) {
      print('Erreur vibration succès: $e');
    }
  }

  // Vibration personnalisée avec durée
  static Future<void> customVibration(int duration) async {
    if (!isEnabled) return;

    try {
      await Vibration.vibrate(duration: duration);
    } catch (e) {
      print('Erreur vibration personnalisée: $e');
    }
  }

  // Arrêter toute vibration en cours
  static Future<void> cancel() async {
    try {
      await Vibration.cancel();
    } catch (e) {
      print('Erreur arrêt vibration: $e');
    }
  }

  // Vérifier si l'appareil a un vibrateur
  static bool get hasVibrator => _hasVibrator;
}



