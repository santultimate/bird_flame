import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class RetentionManager {
  static const String _dailyLoginKey = 'daily_login_streak';
  static const String _lastLoginKey = 'last_login_date';
  static const String _totalPlayTimeKey = 'total_play_time';
  static const String _sessionsCountKey = 'sessions_count';
  static const String _adWatchCountKey = 'ad_watch_count';
  static const String _retentionRewardsKey = 'retention_rewards';

  // Données de rétention
  static int _dailyStreak = 0;
  static DateTime? _lastLogin;
  static int _totalPlayTime = 0;
  static int _sessionsCount = 0;
  static int _adWatchCount = 0;
  static Map<String, bool> _retentionRewards = {};

  // Initialiser le gestionnaire de rétention
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    _dailyStreak = prefs.getInt(_dailyLoginKey) ?? 0;
    _totalPlayTime = prefs.getInt(_totalPlayTimeKey) ?? 0;
    _sessionsCount = prefs.getInt(_sessionsCountKey) ?? 0;
    _adWatchCount = prefs.getInt(_adWatchCountKey) ?? 0;

    final lastLoginString = prefs.getString(_lastLoginKey);
    if (lastLoginString != null) {
      _lastLogin = DateTime.parse(lastLoginString);
    }

    final rewardsString = prefs.getString(_retentionRewardsKey);
    if (rewardsString != null) {
      _retentionRewards = Map<String, bool>.from(json.decode(rewardsString));
    }

    // Vérifier la connexion quotidienne
    await _checkDailyLogin();

    print(
        'RetentionManager initialisé - Streak: $_dailyStreak, Sessions: $_sessionsCount');
  }

  // Vérifier la connexion quotidienne
  static Future<void> _checkDailyLogin() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_lastLogin == null) {
      // Première connexion
      _dailyStreak = 1;
      _lastLogin = today;
    } else {
      final lastLoginDay =
          DateTime(_lastLogin!.year, _lastLogin!.month, _lastLogin!.day);
      final daysDifference = today.difference(lastLoginDay).inDays;

      if (daysDifference == 1) {
        // Connexion quotidienne
        _dailyStreak++;
        _lastLogin = today;
      } else if (daysDifference > 1) {
        // Streak perdu
        _dailyStreak = 1;
        _lastLogin = today;
      }
      // Si daysDifference == 0, c'est le même jour, on ne fait rien
    }

    await _saveData();
  }

  // Incrémenter le nombre de sessions
  static Future<void> incrementSession() async {
    _sessionsCount++;
    await _saveData();
  }

  // Ajouter du temps de jeu
  static Future<void> addPlayTime(int seconds) async {
    _totalPlayTime += seconds;
    await _saveData();
  }

  // Incrémenter le nombre de publicités regardées
  static Future<void> incrementAdWatch() async {
    _adWatchCount++;
    await _saveData();
  }

  // Obtenir les récompenses de rétention disponibles
  static List<RetentionReward> getAvailableRewards() {
    List<RetentionReward> rewards = [];

    // Récompenses basées sur le streak quotidien
    if (_dailyStreak >= 3 && !_retentionRewards.containsKey('streak_3')) {
      rewards.add(RetentionReward(
        id: 'streak_3',
        title: 'Streak de 3 jours',
        description: '50 pièces + Power-up gratuit',
        coins: 50,
        powerUp: 'slowMotion',
        icon: '🔥',
      ));
    }

    if (_dailyStreak >= 7 && !_retentionRewards.containsKey('streak_7')) {
      rewards.add(RetentionReward(
        id: 'streak_7',
        title: 'Streak de 7 jours',
        description: '100 pièces + Skin exclusif',
        coins: 100,
        skin: 'golden_bird',
        icon: '👑',
      ));
    }

    if (_dailyStreak >= 30 && !_retentionRewards.containsKey('streak_30')) {
      rewards.add(RetentionReward(
        id: 'streak_30',
        title: 'Streak de 30 jours',
        description: '500 pièces + Thème exclusif',
        coins: 500,
        theme: 'premium',
        icon: '💎',
      ));
    }

    // Récompenses basées sur le temps de jeu
    if (_totalPlayTime >= 3600 &&
        !_retentionRewards.containsKey('playtime_1h')) {
      rewards.add(RetentionReward(
        id: 'playtime_1h',
        title: '1 heure de jeu',
        description: '25 pièces',
        coins: 25,
        icon: '⏰',
      ));
    }

    if (_totalPlayTime >= 7200 &&
        !_retentionRewards.containsKey('playtime_2h')) {
      rewards.add(RetentionReward(
        id: 'playtime_2h',
        title: '2 heures de jeu',
        description: '50 pièces + Power-up',
        coins: 50,
        powerUp: 'shield',
        icon: '🎮',
      ));
    }

    // Récompenses basées sur les sessions
    if (_sessionsCount >= 10 && !_retentionRewards.containsKey('sessions_10')) {
      rewards.add(RetentionReward(
        id: 'sessions_10',
        title: '10 sessions',
        description: '30 pièces',
        coins: 30,
        icon: '🎯',
      ));
    }

    if (_sessionsCount >= 50 && !_retentionRewards.containsKey('sessions_50')) {
      rewards.add(RetentionReward(
        id: 'sessions_50',
        title: '50 sessions',
        description: '100 pièces + Skin rare',
        coins: 100,
        skin: 'rainbow_bird',
        icon: '🌈',
      ));
    }

    // Récompenses basées sur les publicités regardées
    if (_adWatchCount >= 5 && !_retentionRewards.containsKey('ads_5')) {
      rewards.add(RetentionReward(
        id: 'ads_5',
        title: '5 publicités regardées',
        description: '20 pièces',
        coins: 20,
        icon: '📺',
      ));
    }

    if (_adWatchCount >= 20 && !_retentionRewards.containsKey('ads_20')) {
      rewards.add(RetentionReward(
        id: 'ads_20',
        title: '20 publicités regardées',
        description: '50 pièces + Power-up',
        coins: 50,
        powerUp: 'doublePoints',
        icon: '🎬',
      ));
    }

    return rewards;
  }

  // Réclamer une récompense
  static Future<bool> claimReward(String rewardId) async {
    if (_retentionRewards.containsKey(rewardId)) {
      return false; // Déjà réclamée
    }

    _retentionRewards[rewardId] = true;
    await _saveData();
    return true;
  }

  // Obtenir les statistiques de rétention
  static Map<String, dynamic> getRetentionStats() {
    return {
      'dailyStreak': _dailyStreak,
      'totalPlayTime': _totalPlayTime,
      'sessionsCount': _sessionsCount,
      'adWatchCount': _adWatchCount,
      'lastLogin': _lastLogin?.toIso8601String(),
      'availableRewards': getAvailableRewards().length,
    };
  }

  // Sauvegarder les données
  static Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_dailyLoginKey, _dailyStreak);
    await prefs.setInt(_totalPlayTimeKey, _totalPlayTime);
    await prefs.setInt(_sessionsCountKey, _sessionsCount);
    await prefs.setInt(_adWatchCountKey, _adWatchCount);

    if (_lastLogin != null) {
      await prefs.setString(_lastLoginKey, _lastLogin!.toIso8601String());
    }

    await prefs.setString(_retentionRewardsKey, json.encode(_retentionRewards));
  }

  // Obtenir le niveau de joueur basé sur l'engagement
  static PlayerLevel getPlayerLevel() {
    final score =
        _dailyStreak * 10 + (_totalPlayTime ~/ 3600) * 5 + _sessionsCount * 2;

    if (score >= 500) return PlayerLevel.master;
    if (score >= 300) return PlayerLevel.expert;
    if (score >= 150) return PlayerLevel.advanced;
    if (score >= 50) return PlayerLevel.intermediate;
    return PlayerLevel.beginner;
  }

  // Obtenir les bonus basés sur le niveau
  static Map<String, dynamic> getLevelBonuses() {
    final level = getPlayerLevel();

    switch (level) {
      case PlayerLevel.beginner:
        return {'coinMultiplier': 1.0, 'adCooldown': 30};
      case PlayerLevel.intermediate:
        return {'coinMultiplier': 1.1, 'adCooldown': 25};
      case PlayerLevel.advanced:
        return {'coinMultiplier': 1.2, 'adCooldown': 20};
      case PlayerLevel.expert:
        return {'coinMultiplier': 1.3, 'adCooldown': 15};
      case PlayerLevel.master:
        return {'coinMultiplier': 1.5, 'adCooldown': 10};
    }
  }
}

class RetentionReward {
  final String id;
  final String title;
  final String description;
  final int coins;
  final String? powerUp;
  final String? skin;
  final String? theme;
  final String icon;

  RetentionReward({
    required this.id,
    required this.title,
    required this.description,
    required this.coins,
    this.powerUp,
    this.skin,
    this.theme,
    required this.icon,
  });
}

enum PlayerLevel {
  beginner,
  intermediate,
  advanced,
  expert,
  master,
}
