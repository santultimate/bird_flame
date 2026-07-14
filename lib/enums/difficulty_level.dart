enum DifficultyLevel {
  easy,
  normal,
  hard,
  extreme,
  nightmare,
}

extension DifficultyLevelExtension on DifficultyLevel {
  String get displayName {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Facile';
      case DifficultyLevel.normal:
        return 'Normal';
      case DifficultyLevel.hard:
        return 'Difficile';
      case DifficultyLevel.extreme:
        return 'Extrême';
      case DifficultyLevel.nightmare:
        return 'Cauchemar';
    }
  }

  String get description {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Vitesse lente, plus de temps pour réagir';
      case DifficultyLevel.normal:
        return 'Vitesse standard, équilibré';
      case DifficultyLevel.hard:
        return 'Vitesse rapide, défi intense';
      case DifficultyLevel.extreme:
        return 'Vitesse maximale, pour les experts';
      case DifficultyLevel.nightmare:
        return 'Seuls les meilleurs survivront';
    }
  }

  double get gameSpeed {
    switch (this) {
      case DifficultyLevel.easy:
        return 150.0;
      case DifficultyLevel.normal:
        return 200.0;
      case DifficultyLevel.hard:
        return 250.0;
      case DifficultyLevel.extreme:
        return 300.0;
      case DifficultyLevel.nightmare:
        return 350.0;
    }
  }

  /// Max downward speed (px/s).
  double get maxFallSpeed {
    switch (this) {
      case DifficultyLevel.easy:
        return 420.0;
      case DifficultyLevel.normal:
        return 500.0;
      case DifficultyLevel.hard:
        return 580.0;
      case DifficultyLevel.extreme:
        return 660.0;
      case DifficultyLevel.nightmare:
        return 740.0;
    }
  }

  /// Gravity acceleration (px/s²).
  double get gravity {
    switch (this) {
      case DifficultyLevel.easy:
        return 980.0;
      case DifficultyLevel.normal:
        return 1200.0;
      case DifficultyLevel.hard:
        return 1400.0;
      case DifficultyLevel.extreme:
        return 1600.0;
      case DifficultyLevel.nightmare:
        return 1800.0;
    }
  }

  /// Upward impulse applied on tap (px/s, negative = up).
  double get flapImpulse {
    switch (this) {
      case DifficultyLevel.easy:
        return -320.0;
      case DifficultyLevel.normal:
        return -360.0;
      case DifficultyLevel.hard:
        return -400.0;
      case DifficultyLevel.extreme:
        return -440.0;
      case DifficultyLevel.nightmare:
        return -480.0;
    }
  }

  /// Legacy alias used by older callers.
  double get birdVelocity => maxFallSpeed;

  double get pipeInterval {
    switch (this) {
      case DifficultyLevel.easy:
        return 2.0;
      case DifficultyLevel.normal:
        return 1.5;
      case DifficultyLevel.hard:
        return 1.2;
      case DifficultyLevel.extreme:
        return 1.0;
      case DifficultyLevel.nightmare:
        return 0.8;
    }
  }

  /// How often wind gusts can start (seconds).
  double get windInterval {
    switch (this) {
      case DifficultyLevel.easy:
        return 7.0;
      case DifficultyLevel.normal:
        return 5.5;
      case DifficultyLevel.hard:
        return 4.5;
      case DifficultyLevel.extreme:
        return 3.5;
      case DifficultyLevel.nightmare:
        return 2.8;
    }
  }

  double get windForce {
    switch (this) {
      case DifficultyLevel.easy:
        return 180.0;
      case DifficultyLevel.normal:
        return 240.0;
      case DifficultyLevel.hard:
        return 300.0;
      case DifficultyLevel.extreme:
        return 360.0;
      case DifficultyLevel.nightmare:
        return 420.0;
    }
  }

  double get scoreMultiplier {
    switch (this) {
      case DifficultyLevel.easy:
        return 1.0;
      case DifficultyLevel.normal:
        return 1.0;
      case DifficultyLevel.hard:
        return 1.5;
      case DifficultyLevel.extreme:
        return 2.0;
      case DifficultyLevel.nightmare:
        return 3.0;
    }
  }

  int get requiredScore {
    switch (this) {
      case DifficultyLevel.easy:
      case DifficultyLevel.normal:
        return 0;
      case DifficultyLevel.hard:
        return 50;
      case DifficultyLevel.extreme:
        return 100;
      case DifficultyLevel.nightmare:
        return 150;
    }
  }

  int get color {
    switch (this) {
      case DifficultyLevel.easy:
        return 0xFF4CAF50;
      case DifficultyLevel.normal:
        return 0xFF2196F3;
      case DifficultyLevel.hard:
        return 0xFFFF9800;
      case DifficultyLevel.extreme:
        return 0xFFF44336;
      case DifficultyLevel.nightmare:
        return 0xFF9C27B0;
    }
  }

  bool isUnlocked(int playerHighScore) {
    return playerHighScore >= requiredScore;
  }

  Map<String, dynamic> get gameSettings => {
        'gameSpeed': gameSpeed,
        'pipeInterval': pipeInterval,
        'birdVelocity': maxFallSpeed,
        'maxFallSpeed': maxFallSpeed,
        'gravity': gravity,
        'flapImpulse': flapImpulse,
        'windInterval': windInterval,
        'windForce': windForce,
        'scoreMultiplier': scoreMultiplier,
      };
}
