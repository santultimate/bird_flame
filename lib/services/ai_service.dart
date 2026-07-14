import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:bird_flame/models/player_profile.dart';
import 'package:bird_flame/enums/difficulty_level.dart';
import 'package:bird_flame/services/analytics_service.dart';

class AIService {
  static Interpreter? _model;
  static bool _isInitialized = false;

  // AI-powered features
  static Future<void> initialize() async {
    try {
      // Load TensorFlow Lite model for difficulty prediction
      _model = await Interpreter.fromAsset(
          'assets/models/difficulty_predictor.tflite');
      _isInitialized = true;

      await AnalyticsService.logCustomEvent(
        eventName: 'ai_service_initialized',
        parameters: {'model_loaded': true},
      );
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'AIService.initialize',
      );
      _isInitialized = false;
    }
  }

  // Adaptive Difficulty System
  static DifficultyLevel predictOptimalDifficulty(PlayerProfile profile) {
    if (!_isInitialized) return DifficultyLevel.normal;

    try {
      // Prepare input features for the AI model
      final inputFeatures = _preparePlayerFeatures(profile);

      // Run prediction
      final output = List.filled(1, 0.0).reshape([1, 1]);
      _model?.run(inputFeatures, output);

      final predictedScore = output[0][0];
      return _scoreToDifficulty(predictedScore);
    } catch (e) {
      AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'AIService.predictOptimalDifficulty',
      );
      return DifficultyLevel.normal;
    }
  }

  // Smart Power-up Recommendations
  static List<String> recommendPowerUps(
      PlayerProfile profile, int currentScore) {
    final recommendations = <String>[];

    // Analyze player performance patterns
    final averageScore = profile.averageScore;
    final winRate = profile.winRate;
    final recentPerformance = _analyzeRecentPerformance(profile);

    // Recommend based on performance patterns
    if (currentScore < averageScore * 0.5) {
      recommendations.add('shield'); // Help struggling players
    }

    if (winRate < 0.3) {
      recommendations.add('slowMotion'); // Help with timing
    }

    if (recentPerformance.isImproving) {
      recommendations.add('doublePoints'); // Reward improvement
    }

    if (profile.coins > 100) {
      recommendations.add('revive'); // Premium option for rich players
    }

    return recommendations;
  }

  // Personalized Theme Suggestions
  static List<String> suggestThemes(PlayerProfile profile) {
    final suggestions = <String>[];

    // Analyze player preferences
    final playTime = profile.totalPlayTime;
    final gamesPlayed = profile.gamesPlayed;
    final averageSession = playTime / gamesPlayed;

    // Suggest themes based on play patterns
    if (averageSession > 300) {
      // Long sessions
      suggestions.addAll(['calm', 'ocean', 'forest']);
    } else if (averageSession < 60) {
      // Quick sessions
      suggestions.addAll(['energetic', 'neon', 'cyber']);
    }

    // Suggest based on performance
    if (profile.highScore > 100) {
      suggestions.add('premium');
    }

    return suggestions;
  }

  // Smart Achievement System
  static List<String> predictNextAchievements(PlayerProfile profile) {
    final predictions = <String>[];

    // Analyze current progress
    final score = profile.highScore;
    final gamesPlayed = profile.gamesPlayed;
    final playTime = profile.totalPlayTime;

    // Predict achievable goals
    if (score >= 50 && !profile.achievements.contains('score_50')) {
      predictions.add('score_50');
    }

    if (gamesPlayed >= 10 &&
        !profile.achievements.contains('persistent_player')) {
      predictions.add('persistent_player');
    }

    if (playTime >= 3600 &&
        !profile.achievements.contains('dedicated_player')) {
      predictions.add('dedicated_player');
    }

    return predictions;
  }

  // Dynamic Pricing System
  static int calculateDynamicPrice(String itemType, PlayerProfile profile) {
    final basePrice = _getBasePrice(itemType);
    final playerWealth = profile.coins;
    final engagement = _calculateEngagement(profile);

    // Adjust price based on player behavior
    double multiplier = 1.0;

    if (playerWealth > 500) {
      multiplier *= 1.2; // Increase price for wealthy players
    }

    if (engagement > 0.8) {
      multiplier *= 0.9; // Discount for highly engaged players
    }

    return (basePrice * multiplier).round();
  }

  // Churn Prediction
  static double predictChurnRisk(PlayerProfile profile) {
    final daysSinceLastPlay =
        DateTime.now().difference(profile.lastPlayedAt).inDays;
    final gamesPlayed = profile.gamesPlayed;
    final averageScore = profile.averageScore;

    double risk = 0.0;

    // Time-based risk
    if (daysSinceLastPlay > 7) risk += 0.3;
    if (daysSinceLastPlay > 14) risk += 0.4;
    if (daysSinceLastPlay > 30) risk += 0.3;

    // Engagement-based risk
    if (gamesPlayed < 5) risk += 0.2;
    if (averageScore < 10) risk += 0.2;

    return risk.clamp(0.0, 1.0);
  }

  // Smart Notification Timing
  static DateTime predictOptimalNotificationTime(PlayerProfile profile) {
    // Analyze player's historical play patterns
    final lastPlayTime = profile.lastPlayedAt;
    final averageSession = profile.totalPlayTime / profile.gamesPlayed;

    // Predict next optimal play time
    final nextPlayTime = lastPlayTime.add(Duration(
      hours: (averageSession / 60).round(),
    ));

    return nextPlayTime;
  }

  // Helper Methods
  static List<List<double>> _preparePlayerFeatures(PlayerProfile profile) {
    return [
      [
        profile.level.toDouble(),
        profile.experience.toDouble(),
        profile.highScore.toDouble(),
        profile.gamesPlayed.toDouble(),
        profile.totalPlayTime.toDouble(),
        profile.winRate,
        profile.averageScore,
      ]
    ];
  }

  static DifficultyLevel _scoreToDifficulty(double score) {
    if (score < 0.2) return DifficultyLevel.easy;
    if (score < 0.4) return DifficultyLevel.normal;
    if (score < 0.6) return DifficultyLevel.hard;
    if (score < 0.8) return DifficultyLevel.extreme;
    return DifficultyLevel.nightmare;
  }

  static int _getBasePrice(String itemType) {
    switch (itemType) {
      case 'power_up':
        return 25;
      case 'skin':
        return 100;
      case 'premium':
        return 500;
      default:
        return 50;
    }
  }

  static double _calculateEngagement(PlayerProfile profile) {
    final gamesPlayed = profile.gamesPlayed;
    final totalTime = profile.totalPlayTime;
    final averageSession = totalTime / gamesPlayed;

    // Calculate engagement score (0-1)
    final sessionScore = (averageSession / 300).clamp(0.0, 1.0);
    final frequencyScore = (gamesPlayed / 100).clamp(0.0, 1.0);

    return (sessionScore + frequencyScore) / 2;
  }

  static _PerformanceAnalysis _analyzeRecentPerformance(PlayerProfile profile) {
    // Simplified performance analysis
    final recentScores = profile.highScores.take(5).toList();
    if (recentScores.length < 2) {
      return _PerformanceAnalysis(isImproving: false, trend: 0.0);
    }

    final trend = recentScores.last - recentScores.first;
    return _PerformanceAnalysis(
      isImproving: trend > 0,
      trend: trend.toDouble(),
    );
  }

  // Cleanup
  static void dispose() {
    _model?.close();
    _model = null;
    _isInitialized = false;
  }
}

class _PerformanceAnalysis {
  final bool isImproving;
  final double trend;

  _PerformanceAnalysis({
    required this.isImproving,
    required this.trend,
  });
}
