import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:bird_flame/models/player_profile.dart';
import 'package:bird_flame/models/settings.dart';
import 'package:bird_flame/services/analytics_service.dart';
import 'package:bird_flame/enums/bird_skin.dart';
import 'package:bird_flame/enums/difficulty_level.dart';
import 'dart:convert';

class CloudSaveService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Player Profile Management
  static Future<bool> savePlayerProfile(PlayerProfile profile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final profileData = _profileToMap(profile);
      await _firestore
          .collection('players')
          .doc(user.uid)
          .set(profileData, SetOptions(merge: true));

      await AnalyticsService.logCustomEvent(
        eventName: 'cloud_save_success',
        parameters: {'data_type': 'player_profile'},
      );

      return true;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.savePlayerProfile',
      );
      return false;
    }
  }

  static Future<PlayerProfile?> loadPlayerProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('players').doc(user.uid).get();

      if (doc.exists) {
        return _mapToProfile(doc.data()!);
      }
      return null;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.loadPlayerProfile',
      );
      return null;
    }
  }

  // Settings Management
  static Future<bool> saveSettings(AppSettings settings) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final settingsData = _settingsToMap(settings);
      await _firestore
          .collection('settings')
          .doc(user.uid)
          .set(settingsData, SetOptions(merge: true));

      return true;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.saveSettings',
      );
      return false;
    }
  }

  static Future<AppSettings?> loadSettings() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('settings').doc(user.uid).get();

      if (doc.exists) {
        return _mapToSettings(doc.data()!);
      }
      return null;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.loadSettings',
      );
      return null;
    }
  }

  // Leaderboard Management
  static Future<bool> submitScore({
    required int score,
    required String difficulty,
    required int pipesPassed,
    required Duration playTime,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final scoreData = {
        'playerId': user.uid,
        'username': user.displayName ?? 'Anonymous',
        'score': score,
        'difficulty': difficulty,
        'pipesPassed': pipesPassed,
        'playTime': playTime.inSeconds,
        'timestamp': FieldValue.serverTimestamp(),
        'avatarUrl': user.photoURL,
      };

      await _firestore
          .collection('leaderboards')
          .doc(difficulty)
          .collection('scores')
          .add(scoreData);

      await AnalyticsService.logCustomEvent(
        eventName: 'score_submitted',
        parameters: {
          'score': score,
          'difficulty': difficulty,
        },
      );

      return true;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.submitScore',
      );
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getLeaderboard({
    required String difficulty,
    int limit = 100,
  }) async {
    try {
      final query = await _firestore
          .collection('leaderboards')
          .doc(difficulty)
          .collection('scores')
          .orderBy('score', descending: true)
          .limit(limit)
          .get();

      return query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.getLeaderboard',
      );
      return [];
    }
  }

  // Achievement System
  static Future<bool> unlockAchievement({
    required String achievementId,
    required String achievementName,
    required String description,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final achievementData = {
        'achievementId': achievementId,
        'achievementName': achievementName,
        'description': description,
        'unlockedAt': FieldValue.serverTimestamp(),
        'playerId': user.uid,
      };

      await _firestore
          .collection('achievements')
          .doc(user.uid)
          .collection('unlocked')
          .doc(achievementId)
          .set(achievementData, SetOptions(merge: true));

      await AnalyticsService.logAchievementUnlocked(
        achievementId: achievementId,
        achievementName: achievementName,
      );

      return true;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.unlockAchievement',
      );
      return false;
    }
  }

  // Social Features
  static Future<bool> shareScore({
    required int score,
    required String difficulty,
    required String message,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final shareData = {
        'playerId': user.uid,
        'username': user.displayName ?? 'Anonymous',
        'score': score,
        'difficulty': difficulty,
        'message': message,
        'sharedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('shared_scores').add(shareData);

      return true;
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.shareScore',
      );
      return false;
    }
  }

  // Backup and Restore
  static Future<String?> createBackup() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final profile = await loadPlayerProfile();
      final settings = await loadSettings();

      if (profile == null || settings == null) return null;

      final backupData = {
        'profile': _profileToMap(profile),
        'settings': _settingsToMap(settings),
        'createdAt': DateTime.now().toIso8601String(),
        'version': '2.0.0',
      };

      final backupJson = jsonEncode(backupData);
      final backupRef = _storage
          .ref()
          .child('backups')
          .child(user.uid)
          .child('backup_${DateTime.now().millisecondsSinceEpoch}.json');

      await backupRef.putString(backupJson);
      return await backupRef.getDownloadURL();
    } catch (e) {
      await AnalyticsService.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
        context: 'CloudSaveService.createBackup',
      );
      return null;
    }
  }

  // Data Conversion Methods
  static Map<String, dynamic> _profileToMap(PlayerProfile profile) {
    return {
      'id': profile.id,
      'username': profile.username,
      'avatarUrl': profile.avatarUrl,
      'level': profile.level,
      'experience': profile.experience,
      'coins': profile.coins,
      'gems': profile.gems,
      'highScore': profile.highScore,
      'highScores': profile.highScores,
      'gamesPlayed': profile.gamesPlayed,
      'totalPlayTime': profile.totalPlayTime,
      'pipesPassed': profile.pipesPassed,
      'totalDeaths': profile.totalDeaths,
      'averageScore': profile.averageScore,
      'achievements': profile.achievements,
      'unlockedSkins': profile.unlockedSkins.map((e) => e.name).toList(),
      'selectedSkin': profile.selectedSkin.name,
      'preferredDifficulty': profile.preferredDifficulty.name,
      'isPremium': profile.isPremium,
      'createdAt': profile.createdAt.toIso8601String(),
      'lastPlayedAt': profile.lastPlayedAt.toIso8601String(),
      'powerUpInventory': profile.powerUpInventory,
      'statistics': profile.statistics,
    };
  }

  static PlayerProfile _mapToProfile(Map<String, dynamic> data) {
    return PlayerProfile(
      id: data['id'] ?? '',
      username: data['username'] ?? 'Player',
      avatarUrl: data['avatarUrl'],
      level: data['level'] ?? 1,
      experience: data['experience'] ?? 0,
      coins: data['coins'] ?? 0,
      gems: data['gems'] ?? 0,
      highScore: data['highScore'] ?? 0,
      highScores: List<int>.from(data['highScores'] ?? []),
      gamesPlayed: data['gamesPlayed'] ?? 0,
      totalPlayTime: data['totalPlayTime'] ?? 0,
      pipesPassed: data['pipesPassed'] ?? 0,
      totalDeaths: data['totalDeaths'] ?? 0,
      averageScore: (data['averageScore'] ?? 0.0).toDouble(),
      achievements: List<String>.from(data['achievements'] ?? []),
      unlockedSkins: (data['unlockedSkins'] as List<dynamic>?)
              ?.map((e) => BirdSkin.values.firstWhere((skin) => skin.name == e))
              .toList() ??
          [BirdSkin.classic],
      selectedSkin: BirdSkin.values.firstWhere(
        (skin) => skin.name == data['selectedSkin'],
        orElse: () => BirdSkin.classic,
      ),
      preferredDifficulty: DifficultyLevel.values.firstWhere(
        (diff) => diff.name == data['preferredDifficulty'],
        orElse: () => DifficultyLevel.normal,
      ),
      isPremium: data['isPremium'] ?? false,
      createdAt:
          DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      lastPlayedAt: DateTime.parse(
          data['lastPlayedAt'] ?? DateTime.now().toIso8601String()),
      powerUpInventory: Map<String, int>.from(data['powerUpInventory'] ?? {}),
      statistics: Map<String, dynamic>.from(data['statistics'] ?? {}),
    );
  }

  static Map<String, dynamic> _settingsToMap(AppSettings settings) {
    return {
      'audioSettings': {
        'enabled': settings.audioSettings.enabled,
        'volume': settings.audioSettings.volume,
        'musicVolume': settings.audioSettings.musicVolume,
        'sfxVolume': settings.audioSettings.sfxVolume,
      },
      'vibrationSettings': {
        'enabled': settings.vibrationSettings.enabled,
        'intensity': settings.vibrationSettings.intensity.name,
      },
      'adsSettings': {
        'enabled': settings.adsSettings.enabled,
        'showBannerAds': settings.adsSettings.showBannerAds,
        'showInterstitialAds': settings.adsSettings.showInterstitialAds,
        'showRewardedAds': settings.adsSettings.showRewardedAds,
      },
      'graphicsSettings': {
        'quality': settings.graphicsSettings.quality.name,
        'particleEffects': settings.graphicsSettings.particleEffects,
        'animations': settings.graphicsSettings.animations,
        'shadows': settings.graphicsSettings.shadows,
      },
      'difficulty': settings.difficulty.name,
      'selectedTheme': settings.selectedTheme,
      'language': settings.language,
      'notificationsEnabled': settings.notificationsEnabled,
      'cloudSaveEnabled': settings.cloudSaveEnabled,
      'analyticsEnabled': settings.analyticsEnabled,
      'customSettings': settings.customSettings,
    };
  }

  static AppSettings _mapToSettings(Map<String, dynamic> data) {
    return AppSettings(
      audioSettings: AudioSettings(
        enabled: data['audioSettings']['enabled'] ?? true,
        volume: (data['audioSettings']['volume'] ?? 1.0).toDouble(),
        musicVolume: (data['audioSettings']['musicVolume'] ?? 0.7).toDouble(),
        sfxVolume: (data['audioSettings']['sfxVolume'] ?? 1.0).toDouble(),
      ),
      vibrationSettings: VibrationSettings(
        enabled: data['vibrationSettings']['enabled'] ?? true,
        intensity: VibrationIntensity.values.firstWhere(
          (intensity) =>
              intensity.name == data['vibrationSettings']['intensity'],
          orElse: () => VibrationIntensity.medium,
        ),
      ),
      adsSettings: AdsSettings(
        enabled: data['adsSettings']['enabled'] ?? true,
        showBannerAds: data['adsSettings']['showBannerAds'] ?? true,
        showInterstitialAds: data['adsSettings']['showInterstitialAds'] ?? true,
        showRewardedAds: data['adsSettings']['showRewardedAds'] ?? true,
      ),
      graphicsSettings: GraphicsSettings(
        quality: GraphicsQuality.values.firstWhere(
          (quality) => quality.name == data['graphicsSettings']['quality'],
          orElse: () => GraphicsQuality.high,
        ),
        particleEffects: data['graphicsSettings']['particleEffects'] ?? true,
        animations: data['graphicsSettings']['animations'] ?? true,
        shadows: data['graphicsSettings']['shadows'] ?? true,
      ),
      difficulty: DifficultyLevel.values.firstWhere(
        (diff) => diff.name == data['difficulty'],
        orElse: () => DifficultyLevel.normal,
      ),
      selectedTheme: data['selectedTheme'] ?? 'default',
      language: data['language'] ?? 'en',
      notificationsEnabled: data['notificationsEnabled'] ?? true,
      cloudSaveEnabled: data['cloudSaveEnabled'] ?? true,
      analyticsEnabled: data['analyticsEnabled'] ?? true,
      customSettings: Map<String, dynamic>.from(data['customSettings'] ?? {}),
    );
  }
}
