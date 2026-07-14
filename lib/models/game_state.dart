import 'package:bird_flame/enums/difficulty_level.dart';
import 'package:bird_flame/enums/power_up_type.dart';

class GameState {
  final bool isPlaying;
  final bool isPaused;
  final int score;
  final int coinsEarned;
  final DateTime? gameStartTime;
  final DateTime? gameEndTime;
  final DifficultyLevel difficulty;
  final List<PowerUpType> activePowerUps;
  final bool isGameOver;
  final bool isNewRecord;
  final double gameSpeed;
  final int pipesPassed;

  const GameState({
    required this.isPlaying,
    required this.isPaused,
    required this.score,
    required this.coinsEarned,
    this.gameStartTime,
    this.gameEndTime,
    required this.difficulty,
    required this.activePowerUps,
    required this.isGameOver,
    required this.isNewRecord,
    required this.gameSpeed,
    required this.pipesPassed,
  });

  factory GameState.initial() {
    return const GameState(
      isPlaying: false,
      isPaused: false,
      score: 0,
      coinsEarned: 0,
      difficulty: DifficultyLevel.normal,
      activePowerUps: [],
      isGameOver: false,
      isNewRecord: false,
      gameSpeed: 1.0,
      pipesPassed: 0,
    );
  }

  GameState copyWith({
    bool? isPlaying,
    bool? isPaused,
    int? score,
    int? coinsEarned,
    DateTime? gameStartTime,
    DateTime? gameEndTime,
    DifficultyLevel? difficulty,
    List<PowerUpType>? activePowerUps,
    bool? isGameOver,
    bool? isNewRecord,
    double? gameSpeed,
    int? pipesPassed,
  }) {
    return GameState(
      isPlaying: isPlaying ?? this.isPlaying,
      isPaused: isPaused ?? this.isPaused,
      score: score ?? this.score,
      coinsEarned: coinsEarned ?? this.coinsEarned,
      gameStartTime: gameStartTime ?? this.gameStartTime,
      gameEndTime: gameEndTime ?? this.gameEndTime,
      difficulty: difficulty ?? this.difficulty,
      activePowerUps: activePowerUps ?? this.activePowerUps,
      isGameOver: isGameOver ?? this.isGameOver,
      isNewRecord: isNewRecord ?? this.isNewRecord,
      gameSpeed: gameSpeed ?? this.gameSpeed,
      pipesPassed: pipesPassed ?? this.pipesPassed,
    );
  }

  Duration? get gameDuration {
    if (gameStartTime == null) return null;
    final endTime = gameEndTime ?? DateTime.now();
    return endTime.difference(gameStartTime!);
  }

  bool get hasActivePowerUp => activePowerUps.isNotEmpty;

  bool get isPowerUpActive => activePowerUps.isNotEmpty;
}




