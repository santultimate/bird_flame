import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:bird_flame/enums/difficulty_level.dart';
import 'package:bird_flame/enums/bird_skin.dart';
import 'package:bird_flame/enums/power_up_type.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  // Game Events
  static Future<void> logGameStart({
    required DifficultyLevel difficulty,
    required BirdSkin selectedSkin,
  }) async {
    await _analytics.logEvent(
      name: 'game_start',
      parameters: {
        'difficulty': difficulty.name,
        'bird_skin': selectedSkin.name,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logGameEnd({
    required int score,
    required int pipesPassed,
    required Duration playTime,
    required DifficultyLevel difficulty,
    required bool isNewRecord,
    required List<PowerUpType> usedPowerUps,
  }) async {
    await _analytics.logEvent(
      name: 'game_end',
      parameters: {
        'score': score,
        'pipes_passed': pipesPassed,
        'play_time_seconds': playTime.inSeconds,
        'difficulty': difficulty.name,
        'is_new_record': isNewRecord,
        'power_ups_used': usedPowerUps.map((e) => e.name).join(','),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logScoreAchievement({
    required int score,
    required DifficultyLevel difficulty,
  }) async {
    await _analytics.logEvent(
      name: 'score_achievement',
      parameters: {
        'score': score,
        'difficulty': difficulty.name,
        'milestone': _getScoreMilestone(score),
      },
    );
  }

  // User Engagement Events
  static Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  static Future<void> logButtonClick({
    required String buttonName,
    required String screenName,
  }) async {
    await _analytics.logEvent(
      name: 'button_click',
      parameters: {
        'button_name': buttonName,
        'screen_name': screenName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logShopPurchase({
    required String itemType,
    required String itemId,
    required int price,
    required String currency,
  }) async {
    await _analytics.logPurchase(
      currency: currency,
      value: price.toDouble(),
      parameters: {
        'item_type': itemType,
        'item_id': itemId,
      },
    );
  }

  static Future<void> logAdWatched({
    required String adType,
    required String reward,
  }) async {
    await _analytics.logEvent(
      name: 'ad_watched',
      parameters: {
        'ad_type': adType,
        'reward': reward,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  // User Progression Events
  static Future<void> logLevelUp({
    required int newLevel,
    required int experience,
  }) async {
    await _analytics.logEvent(
      name: 'level_up',
      parameters: {
        'new_level': newLevel,
        'experience': experience,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logAchievementUnlocked({
    required String achievementId,
    required String achievementName,
  }) async {
    await _analytics.logEvent(
      name: 'achievement_unlocked',
      parameters: {
        'achievement_id': achievementId,
        'achievement_name': achievementName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logSkinUnlocked({
    required BirdSkin skin,
    required String unlockMethod,
  }) async {
    await _analytics.logEvent(
      name: 'skin_unlocked',
      parameters: {
        'skin_name': skin.name,
        'unlock_method': unlockMethod,
        'skin_rarity': skin.rarity,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  // Performance Events
  static Future<void> logPerformanceMetric({
    required String metricName,
    required double value,
    required String unit,
  }) async {
    await _analytics.logEvent(
      name: 'performance_metric',
      parameters: {
        'metric_name': metricName,
        'value': value,
        'unit': unit,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  // Error Tracking
  static Future<void> logError({
    required String error,
    required StackTrace stackTrace,
    required String context,
  }) async {
    await _crashlytics.recordError(
      error,
      stackTrace,
    );

    await _analytics.logEvent(
      name: 'error_occurred',
      parameters: {
        'error': error,
        'context': context,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  // User Properties
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
  }

  static Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  // Custom Events
  static Future<void> logCustomEvent({
    required String eventName,
    Map<String, dynamic>? parameters,
  }) async {
    await _analytics.logEvent(
      name: eventName,
      parameters: parameters,
    );
  }

  // Helper Methods
  static String _getScoreMilestone(int score) {
    if (score >= 1000) return 'legendary';
    if (score >= 500) return 'epic';
    if (score >= 250) return 'rare';
    if (score >= 100) return 'uncommon';
    if (score >= 50) return 'common';
    if (score >= 25) return 'beginner';
    return 'starter';
  }

  // Session Management
  static Future<void> startSession() async {
    await _analytics.logEvent(name: 'session_start');
  }

  static Future<void> endSession() async {
    await _analytics.logEvent(name: 'session_end');
  }

  // A/B Testing
  static Future<void> logExperiment({
    required String experimentName,
    required String variant,
  }) async {
    await _analytics.logEvent(
      name: 'experiment_exposure',
      parameters: {
        'experiment_name': experimentName,
        'variant': variant,
      },
    );
  }

  // Retention Tracking
  static Future<void> logRetentionEvent({
    required String eventType,
    required int daysSinceInstall,
  }) async {
    await _analytics.logEvent(
      name: 'retention_event',
      parameters: {
        'event_type': eventType,
        'days_since_install': daysSinceInstall,
      },
    );
  }
}
