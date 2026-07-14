class Config {
  // Game Speed
  static const gameSpeed = 200.0;
  static const groundHeight = 110.0;
  static const pipeInterval = 1.5;
  static const birdVelocity = 210;
  static const gravity = 100.0;

  // Feel / physics helpers
  static const maxUpwardSpeed = 420.0;
  static const perfectPassThreshold = 22.0;
  static const windGustDuration = 1.15;

  // Difficulty Levels
  static const easySpeed = 150.0;
  static const normalSpeed = 200.0;
  static const hardSpeed = 250.0;
  static const extremeSpeed = 300.0;

  // Premium Features
  static const powerUpDuration = 5.0; // seconds
  static const slowMotionMultiplier = 0.5;
  static const doublePointsMultiplier = 2.0;

  // Monetization — see lib/config/economy.dart for live balance
  static const coinsPerPoint = 1;
  static const reviveCost = 40;
  static const powerUpCost = 20;
  static const skinCost = 100;
  static const coinReviveCost = 35;

  // Achievements
  static const bronzeScore = 10;
  static const silverScore = 25;
  static const goldScore = 50;
  static const platinumScore = 100;
}
