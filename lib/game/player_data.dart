import 'package:bird_flame/services/power_up_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PlayerData {
  static const String _highScoreKey = 'high_score';
  static const String _highScoresKey = 'high_scores';
  static const String _currentScoreKey = 'current_score';
  static const String _totalGamesPlayedKey = 'total_games_played';
  static const String _totalScoreKey = 'total_score';
  static const String _totalPlayTimeKey = 'total_play_time';
  static const String _coinsKey = 'coins';
  static const String _unlockedSkinsKey = 'unlocked_skins';
  static const String _currentSkinKey = 'current_skin';
  static const String _achievementsKey = 'achievements';
  static const String _isPremiumKey = 'is_premium';
  static const String _pipesPassedKey = 'pipes_passed';
  static const String _totalDeathsKey = 'total_deaths';
  static const String _averageScoreKey = 'average_score';
  static const String _scoreHistoryKey = 'score_history';

  int coins = 0;
  int highScore = 0;
  int currentScore = 0;
  int totalGamesPlayed = 0;
  int totalScore = 0;
  int totalPlayTime = 0; // in seconds
  List<String> unlockedSkins = ['default'];
  String currentSkin = 'default';
  List<String> achievements = [];
  bool isPremium = false;
  List<int> highScores = []; // Liste des meilleurs scores

  // Power-ups: delegated to PowerUpManager (single inventory source)
  int get slowMotionCount => PowerUpManager.slowMotionCount;
  int get doublePointsCount => PowerUpManager.doublePointsCount;
  int get shieldCount => PowerUpManager.shieldCount;
  int get reviveCount => PowerUpManager.reviveCount;

  // Statistics
  int pipesPassed = 0;
  int totalDeaths = 0;
  double averageScore = 0.0;

  // Score history with timestamps
  List<Map<String, dynamic>> scoreHistory = [];

  // Méthodes pour la gestion des scores
  int getCurrentScore() {
    return currentScore;
  }

  int getBestScore() {
    return highScore;
  }

  int getGamesPlayed() {
    return totalGamesPlayed;
  }

  List<int> getHighScores() {
    return List.from(highScores);
  }

  // Obtenir l'historique des scores
  List<Map<String, dynamic>> getScoreHistory() {
    return List.from(scoreHistory);
  }

  // Obtenir les statistiques détaillées des scores
  Map<String, dynamic> getDetailedScoreStats() {
    if (scoreHistory.isEmpty) {
      return {
        'totalGames': 0,
        'averageScore': 0,
        'bestScore': 0,
        'worstScore': 0,
        'totalScore': 0,
        'gamesToday': 0,
        'gamesThisWeek': 0,
        'gamesThisMonth': 0,
      };
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    int gamesToday = 0;
    int gamesThisWeek = 0;
    int gamesThisMonth = 0;
    int totalScore = 0;
    int bestScore = 0;
    int worstScore = scoreHistory.first['score'];

    for (final entry in scoreHistory) {
      final timestamp = entry['timestamp'] as int;
      final score = entry['score'] as int;
      final gameDate = DateTime.fromMillisecondsSinceEpoch(timestamp);

      totalScore += score;
      if (score > bestScore) bestScore = score;
      if (score < worstScore) worstScore = score;

      if (gameDate.isAfter(today)) gamesToday++;
      if (gameDate.isAfter(weekStart)) gamesThisWeek++;
      if (gameDate.isAfter(monthStart)) gamesThisMonth++;
    }

    return {
      'totalGames': scoreHistory.length,
      'averageScore': totalScore / scoreHistory.length,
      'bestScore': bestScore,
      'worstScore': worstScore,
      'totalScore': totalScore,
      'gamesToday': gamesToday,
      'gamesThisWeek': gamesThisWeek,
      'gamesThisMonth': gamesThisMonth,
    };
  }

  // Obtenir des statistiques sur les scores
  Map<String, dynamic> getScoreStats() {
    if (highScores.isEmpty) {
      return {
        'average': 0,
        'total': 0,
        'count': 0,
        'min': 0,
        'max': 0,
      };
    }

    final total = highScores.fold(0, (sum, score) => sum + score);
    final average = total / highScores.length;
    final min = highScores.last;
    final max = highScores.first;

    return {
      'average': average.round(),
      'total': total,
      'count': highScores.length,
      'min': min,
      'max': max,
    };
  }

  void updateHighScore(int score) {
    // Cette méthode appelle simplement addHighScore qui gère tout
    addHighScore(score);
  }

  // Méthodes de persistance
  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      highScore = prefs.getInt(_highScoreKey) ?? 0;
      currentScore = prefs.getInt(_currentScoreKey) ?? 0;
      totalGamesPlayed = prefs.getInt(_totalGamesPlayedKey) ?? 0;
      totalScore = prefs.getInt(_totalScoreKey) ?? 0;
      totalPlayTime = prefs.getInt(_totalPlayTimeKey) ?? 0;
      coins = prefs.getInt(_coinsKey) ?? 0;
      currentSkin = prefs.getString(_currentSkinKey) ?? 'default';
      isPremium = prefs.getBool(_isPremiumKey) ?? false;
      pipesPassed = prefs.getInt(_pipesPassedKey) ?? 0;
      totalDeaths = prefs.getInt(_totalDeathsKey) ?? 0;
      averageScore = prefs.getDouble(_averageScoreKey) ?? 0.0;
      // Power-up stocks live in PowerUpManager — ensure it is initialized first

      // Charger les listes
      final highScoresString = prefs.getString(_highScoresKey);
      if (highScoresString != null) {
        final List<dynamic> scoresList = jsonDecode(highScoresString);
        highScores = scoresList.cast<int>();
      }

      final unlockedSkinsString = prefs.getString(_unlockedSkinsKey);
      if (unlockedSkinsString != null) {
        final List<dynamic> skinsList = jsonDecode(unlockedSkinsString);
        unlockedSkins = skinsList.cast<String>();
      } else {
        unlockedSkins = ['default'];
      }

      final achievementsString = prefs.getString(_achievementsKey);
      if (achievementsString != null) {
        final List<dynamic> achievementsList = jsonDecode(achievementsString);
        achievements = achievementsList.cast<String>();
      }

      // Charger l'historique des scores
      final scoreHistoryString = prefs.getString(_scoreHistoryKey);
      if (scoreHistoryString != null) {
        final List<dynamic> historyList = jsonDecode(scoreHistoryString);
        scoreHistory = historyList.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt(_highScoreKey, highScore);
      await prefs.setInt(_currentScoreKey, currentScore);
      await prefs.setInt(_totalGamesPlayedKey, totalGamesPlayed);
      await prefs.setInt(_totalScoreKey, totalScore);
      await prefs.setInt(_totalPlayTimeKey, totalPlayTime);
      await prefs.setInt(_coinsKey, coins);
      await prefs.setString(_currentSkinKey, currentSkin);
      await prefs.setBool(_isPremiumKey, isPremium);
      await prefs.setInt(_pipesPassedKey, pipesPassed);
      await prefs.setInt(_totalDeathsKey, totalDeaths);
      await prefs.setDouble(_averageScoreKey, averageScore);

      // Sauvegarder les listes
      await prefs.setString(_highScoresKey, jsonEncode(highScores));
      await prefs.setString(_unlockedSkinsKey, jsonEncode(unlockedSkins));
      await prefs.setString(_achievementsKey, jsonEncode(achievements));
      await prefs.setString(_scoreHistoryKey, jsonEncode(scoreHistory));
    } catch (e) {
      print('Erreur lors de la sauvegarde des données: $e');
    }
  }

  Future<void> resetAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Réinitialiser les variables
      coins = 0;
      highScore = 0;
      currentScore = 0;
      totalGamesPlayed = 0;
      totalScore = 0;
      totalPlayTime = 0;
      unlockedSkins = ['default'];
      currentSkin = 'default';
      achievements = [];
      isPremium = false;
      highScores = [];
      pipesPassed = 0;
      totalDeaths = 0;
      averageScore = 0.0;
      scoreHistory = [];
      PowerUpManager.reset();
      await PowerUpManager.initialize();
    } catch (e) {
      print('Erreur lors de la réinitialisation des données: $e');
    }
  }

  // Méthodes mises à jour pour sauvegarder automatiquement
  void addCoins(int amount) {
    coins += amount;
    _saveData();
  }

  Future<void> savePremiumFlag() async {
    await _saveData();
  }

  bool spendCoins(int amount) {
    if (coins >= amount) {
      coins -= amount;
      _saveData();
      return true;
    }
    return false;
  }

  void unlockSkin(String skinName) {
    if (!unlockedSkins.contains(skinName)) {
      unlockedSkins.add(skinName);
      _saveData();
    }
  }

  void unlockAchievement(String achievement) {
    if (!achievements.contains(achievement)) {
      achievements.add(achievement);
      _saveData();
    }
  }

  void updateStatistics(int score, int pipes, int playTime) {
    totalGamesPlayed++;
    totalScore += score;
    totalPlayTime += playTime;
    pipesPassed += pipes;
    totalDeaths++;
    averageScore = totalScore / totalGamesPlayed;
    _saveData();
  }

  void setCurrentScore(int score) {
    currentScore = score;
    _saveData();
  }

  void addHighScore(int score) {
    // Ajouter le nouveau score
    highScores.add(score);

    // Trier par ordre décroissant (du plus haut au plus bas)
    highScores.sort((a, b) => b.compareTo(a));

    // Garder seulement les 10 meilleurs scores
    if (highScores.length > 10) {
      highScores = highScores.take(10).toList();
    }

    // Mettre à jour le meilleur score si nécessaire
    if (score > highScore) {
      highScore = score;
    }

    // Ajouter à l'historique des scores avec timestamp
    final now = DateTime.now();
    final scoreEntry = {
      'score': score,
      'timestamp': now.millisecondsSinceEpoch,
      'date': '${now.day}/${now.month}/${now.year}',
      'time':
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'isNewRecord': score > (highScores.length > 1 ? highScores[1] : 0),
    };

    scoreHistory.insert(0, scoreEntry); // Ajouter au début de la liste

    // Garder seulement les 50 derniers scores dans l'historique
    if (scoreHistory.length > 50) {
      scoreHistory = scoreHistory.take(50).toList();
    }

    print(
        'Score enregistré: $score points le ${scoreEntry['date']} à ${scoreEntry['time']}');
    _saveData();
  }
}
