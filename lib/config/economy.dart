/// Central economy balance for Bird Flame.
/// Tune here — screens/services should not hardcode coin math.
class Economy {
  Economy._();

  // --- Earn ---
  /// Coins granted per point of final score.
  static const double coinsPerScorePoint = 1.0;

  /// Extra coins per perfect pipe pass in the run.
  static const int coinsPerPerfectPass = 2;

  /// Bonus coins per newly unlocked achievement this run.
  static const int coinsPerAchievement = 8;

  /// Soft cap so a runaway score doesn't break the shop.
  static const int maxCoinsPerRun = 200;

  /// Base coins for watching a rewarded ad in the shop.
  static const int rewardedAdBaseCoins = 20;

  // --- Spend ---
  static const int powerUpCost = 20;
  static const int revivePowerUpCost = 40;
  static const int coinReviveCost = 35;
  static const int skinCost = 100;

  // --- Ads / IAP ---
  static const int interstitialMinGames = 3;
  static const int interstitialMinMinutes = 2;
  static const String removeAdsProductId = 'bird_flame_remove_ads';
  static const String premiumDisplayPrice = '4.99€';
}
