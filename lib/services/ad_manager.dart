import 'package:bird_flame/config/ad_units.dart';
import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/services/premium_service.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  static bool _isInitialized = false;
  static bool _adsEnabled = true;

  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;

  static int _gamePlayCount = 0;
  static int _lastAdShown = 0;
  static DateTime? _lastAdTime;

  static int get _interstitialFrequency {
    final bonuses = RetentionManager.getLevelBonuses();
    return bonuses['adFrequency'] as int? ?? Economy.interstitialMinGames;
  }

  static bool _consentRequested = false;
  static bool _sdkStarting = false;

  /// True once the SDK is started (after consent when required).
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  /// Asks for GDPR consent (UMP, AdMob "European regulations" message),
  /// then starts the Mobile Ads SDK only if ads may be requested.
  static Future<void> initialize() async {
    if (_isInitialized || _consentRequested) return;
    _consentRequested = true;

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
          if (formError != null) {
            debugPrint('Consent form error: ${formError.message}');
          }
        });
        await _startSdkIfAllowed();
      },
      (error) async {
        debugPrint('Consent info update failed: ${error.message}');
        // Keep test ads working in debug even without a UMP setup.
        await _startSdkIfAllowed(allowWithoutConsent: !kReleaseMode);
      },
    );
    // Consent given in a previous session lets ads start right away.
    await _startSdkIfAllowed();
  }

  static Future<void> _startSdkIfAllowed({
    bool allowWithoutConsent = false,
  }) async {
    if (_isInitialized || _sdkStarting) return;
    final canRequest = await ConsentInformation.instance.canRequestAds();
    if (!canRequest && !allowWithoutConsent) return;

    _sdkStarting = true;
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      AdUnits.logStatus();

      if (_adsEnabled && !PremiumService.isPremium) {
        _loadInterstitialAd();
        _loadRewardedAd();
      }
      ready.value = true;
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation d\'AdManager: $e');
    } finally {
      _sdkStarting = false;
    }
  }

  /// Whether the user must be offered a way to change their consent.
  static Future<bool> isPrivacyOptionsRequired() async =>
      await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  /// Shows the consent form again (settings > privacy).
  static Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((formError) {
      if (formError != null) {
        debugPrint('Privacy options error: ${formError.message}');
      }
    });
  }

  static void setAdsEnabled(bool enabled) {
    _adsEnabled = enabled && !PremiumService.isPremium;
    if (!_adsEnabled) {
      dispose();
    } else if (_isInitialized) {
      _loadInterstitialAd();
      _loadRewardedAd();
    }
  }

  /// Ads allowed: user toggle + not premium + SDK ready.
  static bool get isEnabled =>
      _adsEnabled && _isInitialized && !PremiumService.isPremium;

  static bool get isRewardedReady => isEnabled && _rewardedAd != null;

  static BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: AdUnits.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {},
        onAdFailedToLoad: (ad, error) {
          print('Bannière échouée: $error');
          ad.dispose();
        },
      ),
    );
  }

  static void _loadInterstitialAd() {
    if (!isEnabled) return;

    InterstitialAd.load(
      adUnitId: AdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  static Future<bool> showInterstitialAd() async {
    if (!isEnabled || _interstitialAd == null) return false;

    try {
      await _interstitialAd!.show();
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> incrementGamePlay() async {
    if (PremiumService.isPremium) return;

    _gamePlayCount++;
    if (_canShowInterstitial()) {
      final shown = await showInterstitialAd();
      if (shown) {
        _lastAdShown = _gamePlayCount;
        _lastAdTime = DateTime.now();
      }
    }
  }

  static bool _canShowInterstitial() {
    if (_gamePlayCount - _lastAdShown < _interstitialFrequency) {
      return false;
    }
    if (_lastAdTime != null) {
      final mins = DateTime.now().difference(_lastAdTime!).inMinutes;
      if (mins < Economy.interstitialMinMinutes) return false;
    }
    return true;
  }

  static void _loadRewardedAd() {
    if (!isEnabled) return;

    RewardedAd.load(
      adUnitId: AdUnits.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewardedAd = null;
              _loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _rewardedAd = null;
              _loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  static Future<bool> showRewardedAd({
    required Function() onRewarded,
    required Function() onFailed,
  }) async {
    if (!isEnabled || _rewardedAd == null) {
      onFailed();
      return false;
    }

    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (_, reward) {
          RetentionManager.incrementAdWatch();
          onRewarded();
        },
      );
      return true;
    } catch (e) {
      onFailed();
      return false;
    }
  }

  static Map<String, dynamic> getAdRewards() {
    final coins = AdRewardTable.rewardedCoins();
    return {
      'coins': coins,
      'description': 'Gagnez $coins pièces !',
    };
  }

  static void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    _interstitialAd = null;
    _rewardedAd = null;
  }
}
