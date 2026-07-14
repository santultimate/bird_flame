import 'package:bird_flame/enums/difficulty_level.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:bird_flame/enums/difficulty_level.dart';

/// Runtime difficulty selection + unlock checks.
/// Settings live on [DifficultyLevel] — single source of truth.
class DifficultyManager {
  static const String _difficultyKey = 'selected_difficulty';
  static const String _highScoreKey = 'high_score';
  static DifficultyLevel _currentDifficulty = DifficultyLevel.normal;
  static int _cachedHighScore = 0;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final difficultyIndex =
        prefs.getInt(_difficultyKey) ?? DifficultyLevel.normal.index;
    if (difficultyIndex >= 0 &&
        difficultyIndex < DifficultyLevel.values.length) {
      _currentDifficulty = DifficultyLevel.values[difficultyIndex];
    } else {
      _currentDifficulty = DifficultyLevel.normal;
    }

    _cachedHighScore = prefs.getInt(_highScoreKey) ?? 0;
  }

  static Future<void> updateHighScore(int score) async {
    if (score <= _cachedHighScore) return;
    _cachedHighScore = score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_highScoreKey, score);
  }

  static DifficultyLevel get currentDifficulty => _currentDifficulty;

  static Future<void> setDifficulty(DifficultyLevel difficulty) async {
    if (!isDifficultyUnlocked(difficulty)) return;
    _currentDifficulty = difficulty;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_difficultyKey, difficulty.index);
  }

  static Map<String, dynamic> getGameSettings() {
    return _currentDifficulty.gameSettings;
  }

  static double getScoreMultiplier() {
    return _currentDifficulty.scoreMultiplier;
  }

  static bool isDifficultyUnlocked(DifficultyLevel difficulty) {
    return difficulty.isUnlocked(_cachedHighScore);
  }

  static String getDifficultyName(DifficultyLevel difficulty) {
    return difficulty.displayName;
  }

  static String getDifficultyDescription(DifficultyLevel difficulty) {
    return difficulty.description;
  }

  static int getDifficultyColor(DifficultyLevel difficulty) {
    return difficulty.color;
  }

  static int getRequiredScore(DifficultyLevel difficulty) {
    return difficulty.requiredScore;
  }
}
