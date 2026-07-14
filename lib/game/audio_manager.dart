import 'package:bird_flame/game/assest.dart';
import 'package:flame_audio/flame_audio.dart';

class AudioManager {
  static bool _isInitialized = false;
  static bool _isEnabled = true;
  static double _volume = 1.0;

  // Initialiser l'audio manager
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Précharger tous les sons
      await FlameAudio.audioCache.loadAll([
        Assets.flying,
        Assets.collision,
        Assets.point,
      ]);

      _isInitialized = true;
      print('Audio Manager initialisé avec succès');
    } catch (e) {
      print('Erreur lors de l\'initialisation audio: $e');
    }
  }

  // Jouer le son de vol
  static void playFly() {
    if (!_isEnabled || !_isInitialized) return;

    try {
      FlameAudio.play(Assets.flying, volume: _volume);
    } catch (e) {
      print('Erreur lors de la lecture du son fly: $e');
    }
  }

  // Jouer le son de collision
  static void playCollision() {
    if (!_isEnabled || !_isInitialized) return;

    try {
      FlameAudio.play(Assets.collision, volume: _volume);
    } catch (e) {
      print('Erreur lors de la lecture du son collision: $e');
    }
  }

  // Jouer le son de point
  static void playPoint() {
    if (!_isEnabled || !_isInitialized) return;

    try {
      FlameAudio.play(Assets.point, volume: _volume);
    } catch (e) {
      print('Erreur lors de la lecture du son point: $e');
    }
  }

  // Activer/désactiver l'audio
  static void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  // Définir le volume (0.0 à 1.0)
  static void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }

  // Obtenir l'état de l'audio
  static bool get isEnabled => _isEnabled;
  static double get volume => _volume;
  static bool get isInitialized => _isInitialized;
}


