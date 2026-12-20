class ScoringService {

  // Types de scores
  static const String scoreTypeNormal = 'normal';
  static const String scoreTypePerfect = 'perfect';
  static const String scoreTypeStreak = 'streak';
  static const String scoreTypeBonus = 'bonus';

  // Multiplicateurs de score
  static const Map<String, double> scoreMultipliers = {
    scoreTypeNormal: 1.0,
    scoreTypePerfect: 1.5,
    scoreTypeStreak: 2.0,
    scoreTypeBonus: 3.0,
  };

  // Seuils d'achievements
  static const Map<String, int> achievementThresholds = {
    'first_score': 1,
    'score_10': 10,
    'score_25': 25,
    'score_50': 50,
    'score_100': 100,
    'score_200': 200,
    'score_500': 500,
    'streak_5': 5,
    'streak_10': 10,
    'streak_20': 20,
    'perfect_game': 1,
    'daily_player': 1,
    'weekly_champion': 1,
  };

  // Structure d'un score
  static Map<String, dynamic> createScoreEntry({
    required int score,
    required String type,
    required int pipesPassed,
    required int playTime,
    required double accuracy,
    List<String>? achievements,
  }) {
    final now = DateTime.now();
    return {
      'score': score,
      'type': type,
      'pipesPassed': pipesPassed,
      'playTime': playTime,
      'accuracy': accuracy,
      'timestamp': now.millisecondsSinceEpoch,
      'date': '${now.day}/${now.month}/${now.year}',
      'time':
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'achievements': achievements ?? [],
      'multiplier': scoreMultipliers[type] ?? 1.0,
      'baseScore': (score / (scoreMultipliers[type] ?? 1.0)).round(),
    };
  }

  // Calculer le score avec multiplicateur
  static int calculateScore({
    required int baseScore,
    required String type,
    required int streak,
    required bool isPerfect,
  }) {
    double multiplier = scoreMultipliers[type] ?? 1.0;

    // Bonus de streak
    if (streak > 0) {
      multiplier += (streak * 0.1);
    }

    // Bonus de jeu parfait
    if (isPerfect) {
      multiplier += 0.5;
    }

    return (baseScore * multiplier).round();
  }

  // Vérifier les achievements
  static List<String> checkAchievements({
    required int score,
    required int streak,
    required int totalGames,
    required List<String> currentAchievements,
    required bool isPerfect,
  }) {
    List<String> newAchievements = [];

    // Achievements de score
    if (score >= achievementThresholds['score_500']! &&
        !currentAchievements.contains('score_500')) {
      newAchievements.add('score_500');
    } else if (score >= achievementThresholds['score_200']! &&
        !currentAchievements.contains('score_200')) {
      newAchievements.add('score_200');
    } else if (score >= achievementThresholds['score_100']! &&
        !currentAchievements.contains('score_100')) {
      newAchievements.add('score_100');
    } else if (score >= achievementThresholds['score_50']! &&
        !currentAchievements.contains('score_50')) {
      newAchievements.add('score_50');
    } else if (score >= achievementThresholds['score_25']! &&
        !currentAchievements.contains('score_25')) {
      newAchievements.add('score_25');
    } else if (score >= achievementThresholds['score_10']! &&
        !currentAchievements.contains('score_10')) {
      newAchievements.add('score_10');
    } else if (score >= achievementThresholds['first_score']! &&
        !currentAchievements.contains('first_score')) {
      newAchievements.add('first_score');
    }

    // Achievements de streak
    if (streak >= achievementThresholds['streak_20']! &&
        !currentAchievements.contains('streak_20')) {
      newAchievements.add('streak_20');
    } else if (streak >= achievementThresholds['streak_10']! &&
        !currentAchievements.contains('streak_10')) {
      newAchievements.add('streak_10');
    } else if (streak >= achievementThresholds['streak_5']! &&
        !currentAchievements.contains('streak_5')) {
      newAchievements.add('streak_5');
    }

    // Achievement de jeu parfait
    if (isPerfect && !currentAchievements.contains('perfect_game')) {
      newAchievements.add('perfect_game');
    }

    // Achievement de joueur quotidien
    if (totalGames >= 1 && !currentAchievements.contains('daily_player')) {
      newAchievements.add('daily_player');
    }

    return newAchievements;
  }

  // Obtenir les statistiques de scoring
  static Map<String, dynamic> getScoringStats(
      List<Map<String, dynamic>> scoreHistory) {
    if (scoreHistory.isEmpty) {
      return {
        'totalGames': 0,
        'averageScore': 0.0,
        'bestScore': 0,
        'totalScore': 0,
        'perfectGames': 0,
        'averageAccuracy': 0.0,
        'bestStreak': 0,
        'scoreDistribution': {},
        'achievementRate': 0.0,
      };
    }

    int totalGames = scoreHistory.length;
    int totalScore = 0;
    int bestScore = 0;
    int perfectGames = 0;
    double totalAccuracy = 0.0;
    int bestStreak = 0;
    Map<String, int> scoreDistribution = {};

    for (final entry in scoreHistory) {
      final score = entry['score'] as int;
      final accuracy = entry['accuracy'] as double;
      final type = entry['type'] as String;

      totalScore += score;
      if (score > bestScore) bestScore = score;
      totalAccuracy += accuracy;

      if (type == scoreTypePerfect) perfectGames++;

      // Distribution des scores par tranches
      if (score < 10) {
        scoreDistribution['0-9'] = (scoreDistribution['0-9'] ?? 0) + 1;
      } else if (score < 25) {
        scoreDistribution['10-24'] = (scoreDistribution['10-24'] ?? 0) + 1;
      } else if (score < 50) {
        scoreDistribution['25-49'] = (scoreDistribution['25-49'] ?? 0) + 1;
      } else if (score < 100) {
        scoreDistribution['50-99'] = (scoreDistribution['50-99'] ?? 0) + 1;
      } else {
        scoreDistribution['100+'] = (scoreDistribution['100+'] ?? 0) + 1;
      }
    }

    return {
      'totalGames': totalGames,
      'averageScore': totalScore / totalGames,
      'bestScore': bestScore,
      'totalScore': totalScore,
      'perfectGames': perfectGames,
      'averageAccuracy': totalAccuracy / totalGames,
      'bestStreak': bestStreak,
      'scoreDistribution': scoreDistribution,
      'achievementRate': (perfectGames / totalGames) * 100,
    };
  }

  // Calculer la précision du jeu
  static double calculateAccuracy({
    required int pipesPassed,
    required int totalPipes,
    required int playTime,
    required int optimalTime,
  }) {
    if (totalPipes == 0) return 0.0;

    double pipeAccuracy = pipesPassed / totalPipes;
    double timeAccuracy =
        optimalTime > 0 ? (optimalTime / playTime).clamp(0.0, 1.0) : 1.0;

    return ((pipeAccuracy * 0.7) + (timeAccuracy * 0.3)).clamp(0.0, 1.0);
  }

  // Déterminer le type de score
  static String determineScoreType({
    required double accuracy,
    required int streak,
    required bool isPerfect,
  }) {
    if (isPerfect) return scoreTypePerfect;
    if (streak >= 10) return scoreTypeStreak;
    if (accuracy >= 0.9) return scoreTypeBonus;
    return scoreTypeNormal;
  }

  // Obtenir les recommandations d'amélioration
  static List<String> getImprovementSuggestions(Map<String, dynamic> stats) {
    List<String> suggestions = [];

    final averageScore = stats['averageScore'] as double;
    final averageAccuracy = stats['averageAccuracy'] as double;
    final perfectGames = stats['perfectGames'] as int;
    final totalGames = stats['totalGames'] as int;

    if (averageScore < 20) {
      suggestions
          .add('Concentrez-vous sur la régularité plutôt que sur la vitesse');
    }

    if (averageAccuracy < 0.7) {
      suggestions.add('Améliorez votre timing pour passer plus de piliers');
    }

    if (perfectGames == 0 && totalGames > 10) {
      suggestions.add('Essayez de jouer plus lentement pour un jeu parfait');
    }

    if (averageScore > 50) {
      suggestions.add('Excellent ! Essayez maintenant les défis de streak');
    }

    return suggestions;
  }
}


