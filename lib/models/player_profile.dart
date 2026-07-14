import 'package:bird_flame/enums/bird_skin.dart';
import 'package:bird_flame/enums/difficulty_level.dart';

class PlayerProfile {
  final String id;
  final String username;
  final String? avatarUrl;
  final int level;
  final int experience;
  final int coins;
  final int gems;
  final int highScore;
  final List<int> highScores;
  final int gamesPlayed;
  final int totalPlayTime; // in seconds
  final int pipesPassed;
  final int totalDeaths;
  final double averageScore;
  final List<String> achievements;
  final List<BirdSkin> unlockedSkins;
  final BirdSkin selectedSkin;
  final DifficultyLevel preferredDifficulty;
  final bool isPremium;
  final DateTime createdAt;
  final DateTime lastPlayedAt;
  final Map<String, int> powerUpInventory;
  final Map<String, dynamic> statistics;

  const PlayerProfile({
    required this.id,
    required this.username,
    this.avatarUrl,
    required this.level,
    required this.experience,
    required this.coins,
    required this.gems,
    required this.highScore,
    required this.highScores,
    required this.gamesPlayed,
    required this.totalPlayTime,
    required this.pipesPassed,
    required this.totalDeaths,
    required this.averageScore,
    required this.achievements,
    required this.unlockedSkins,
    required this.selectedSkin,
    required this.preferredDifficulty,
    required this.isPremium,
    required this.createdAt,
    required this.lastPlayedAt,
    required this.powerUpInventory,
    required this.statistics,
  });

  factory PlayerProfile.initial() {
    final now = DateTime.now();
    return PlayerProfile(
      id: '',
      username: 'Player',
      level: 1,
      experience: 0,
      coins: 0,
      gems: 0,
      highScore: 0,
      highScores: [],
      gamesPlayed: 0,
      totalPlayTime: 0,
      pipesPassed: 0,
      totalDeaths: 0,
      averageScore: 0.0,
      achievements: [],
      unlockedSkins: [BirdSkin.classic],
      selectedSkin: BirdSkin.classic,
      preferredDifficulty: DifficultyLevel.normal,
      isPremium: false,
      createdAt: now,
      lastPlayedAt: now,
      powerUpInventory: {},
      statistics: {},
    );
  }

  PlayerProfile copyWith({
    String? id,
    String? username,
    String? avatarUrl,
    int? level,
    int? experience,
    int? coins,
    int? gems,
    int? highScore,
    List<int>? highScores,
    int? gamesPlayed,
    int? totalPlayTime,
    int? pipesPassed,
    int? totalDeaths,
    double? averageScore,
    List<String>? achievements,
    List<BirdSkin>? unlockedSkins,
    BirdSkin? selectedSkin,
    DifficultyLevel? preferredDifficulty,
    bool? isPremium,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
    Map<String, int>? powerUpInventory,
    Map<String, dynamic>? statistics,
  }) {
    return PlayerProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
      highScore: highScore ?? this.highScore,
      highScores: highScores ?? this.highScores,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      totalPlayTime: totalPlayTime ?? this.totalPlayTime,
      pipesPassed: pipesPassed ?? this.pipesPassed,
      totalDeaths: totalDeaths ?? this.totalDeaths,
      averageScore: averageScore ?? this.averageScore,
      achievements: achievements ?? this.achievements,
      unlockedSkins: unlockedSkins ?? this.unlockedSkins,
      selectedSkin: selectedSkin ?? this.selectedSkin,
      preferredDifficulty: preferredDifficulty ?? this.preferredDifficulty,
      isPremium: isPremium ?? this.isPremium,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      powerUpInventory: powerUpInventory ?? this.powerUpInventory,
      statistics: statistics ?? this.statistics,
    );
  }

  // Calculated properties
  int get experienceToNextLevel {
    return (level * 100) - experience;
  }

  double get levelProgress {
    final currentLevelExp = (level - 1) * 100;
    final nextLevelExp = level * 100;
    final progress =
        (experience - currentLevelExp) / (nextLevelExp - currentLevelExp);
    return progress.clamp(0.0, 1.0);
  }

  Duration get totalPlayTimeDuration {
    return Duration(seconds: totalPlayTime);
  }

  String get formattedTotalPlayTime {
    final duration = totalPlayTimeDuration;
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    } else {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    }
  }

  double get winRate {
    if (gamesPlayed == 0) return 0.0;
    return (gamesPlayed - totalDeaths) / gamesPlayed;
  }

  List<int> get topScores {
    final sortedScores = List<int>.from(highScores);
    sortedScores.sort((a, b) => b.compareTo(a));
    return sortedScores.take(10).toList();
  }
}




