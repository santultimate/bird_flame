import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bird_flame/models/game_state.dart';
import 'package:bird_flame/models/player_profile.dart';
import 'package:bird_flame/models/settings.dart';
import 'package:bird_flame/services/analytics_service.dart';
import 'package:bird_flame/services/cloud_save_service.dart';
import 'package:bird_flame/enums/difficulty_level.dart';

// Global app state providers using Riverpod
final gameStateProvider =
    StateNotifierProvider<GameStateNotifier, GameState>((ref) {
  return GameStateNotifier();
});

final playerProfileProvider =
    StateNotifierProvider<PlayerProfileNotifier, PlayerProfile>((ref) {
  return PlayerProfileNotifier();
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

final analyticsProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

final cloudSaveProvider = Provider<CloudSaveService>((ref) {
  return CloudSaveService();
});

// Game state notifier
class GameStateNotifier extends StateNotifier<GameState> {
  GameStateNotifier() : super(GameState.initial());

  void startGame() {
    state = state.copyWith(
      isPlaying: true,
      isPaused: false,
      score: 0,
      gameStartTime: DateTime.now(),
    );
  }

  void pauseGame() {
    state = state.copyWith(isPaused: true);
  }

  void resumeGame() {
    state = state.copyWith(isPaused: false);
  }

  void endGame(int finalScore) {
    state = state.copyWith(
      isPlaying: false,
      isPaused: false,
      score: finalScore,
      gameEndTime: DateTime.now(),
    );
  }

  void updateScore(int newScore) {
    state = state.copyWith(score: newScore);
  }

  void resetGame() {
    state = GameState.initial();
  }
}

// Player profile notifier
class PlayerProfileNotifier extends StateNotifier<PlayerProfile> {
  PlayerProfileNotifier() : super(PlayerProfile.initial());

  void updateHighScore(int score) {
    if (score > state.highScore) {
      state = state.copyWith(highScore: score);
    }
  }

  void addCoins(int amount) {
    state = state.copyWith(coins: state.coins + amount);
  }

  void spendCoins(int amount) {
    if (state.coins >= amount) {
      state = state.copyWith(coins: state.coins - amount);
    }
  }

  void unlockAchievement(String achievementId) {
    if (!state.achievements.contains(achievementId)) {
      state = state.copyWith(
        achievements: [...state.achievements, achievementId],
      );
    }
  }

  void updateStatistics({
    int? gamesPlayed,
    int? totalPlayTime,
    int? pipesPassed,
  }) {
    state = state.copyWith(
      gamesPlayed: gamesPlayed ?? state.gamesPlayed,
      totalPlayTime: totalPlayTime ?? state.totalPlayTime,
      pipesPassed: pipesPassed ?? state.pipesPassed,
    );
  }
}

// Settings notifier
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings.defaultSettings());

  void updateAudioSettings({
    bool? enabled,
    double? volume,
  }) {
    state = state.copyWith(
      audioSettings: state.audioSettings.copyWith(
        enabled: enabled ?? state.audioSettings.enabled,
        volume: volume ?? state.audioSettings.volume,
      ),
    );
  }

  void updateVibrationSettings(bool enabled) {
    state = state.copyWith(
      vibrationSettings: state.vibrationSettings.copyWith(enabled: enabled),
    );
  }

  void updateAdsSettings(bool enabled) {
    state = state.copyWith(
      adsSettings: state.adsSettings.copyWith(enabled: enabled),
    );
  }

  void updateDifficulty(DifficultyLevel difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void updateTheme(String themeId) {
    state = state.copyWith(selectedTheme: themeId);
  }
}
