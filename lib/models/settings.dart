import 'package:bird_flame/enums/difficulty_level.dart';

class AppSettings {
  final AudioSettings audioSettings;
  final VibrationSettings vibrationSettings;
  final AdsSettings adsSettings;
  final GraphicsSettings graphicsSettings;
  final DifficultyLevel difficulty;
  final String selectedTheme;
  final String language;
  final bool notificationsEnabled;
  final bool cloudSaveEnabled;
  final bool analyticsEnabled;
  final Map<String, dynamic> customSettings;

  const AppSettings({
    required this.audioSettings,
    required this.vibrationSettings,
    required this.adsSettings,
    required this.graphicsSettings,
    required this.difficulty,
    required this.selectedTheme,
    required this.language,
    required this.notificationsEnabled,
    required this.cloudSaveEnabled,
    required this.analyticsEnabled,
    required this.customSettings,
  });

  factory AppSettings.defaultSettings() {
    return const AppSettings(
      audioSettings: AudioSettings(
        enabled: true,
        volume: 1.0,
        musicVolume: 0.7,
        sfxVolume: 1.0,
      ),
      vibrationSettings: VibrationSettings(
        enabled: true,
        intensity: VibrationIntensity.medium,
      ),
      adsSettings: AdsSettings(
        enabled: true,
        showBannerAds: true,
        showInterstitialAds: true,
        showRewardedAds: true,
      ),
      graphicsSettings: GraphicsSettings(
        quality: GraphicsQuality.high,
        particleEffects: true,
        animations: true,
        shadows: true,
      ),
      difficulty: DifficultyLevel.normal,
      selectedTheme: 'default',
      language: 'en',
      notificationsEnabled: true,
      cloudSaveEnabled: true,
      analyticsEnabled: true,
      customSettings: {},
    );
  }

  AppSettings copyWith({
    AudioSettings? audioSettings,
    VibrationSettings? vibrationSettings,
    AdsSettings? adsSettings,
    GraphicsSettings? graphicsSettings,
    DifficultyLevel? difficulty,
    String? selectedTheme,
    String? language,
    bool? notificationsEnabled,
    bool? cloudSaveEnabled,
    bool? analyticsEnabled,
    Map<String, dynamic>? customSettings,
  }) {
    return AppSettings(
      audioSettings: audioSettings ?? this.audioSettings,
      vibrationSettings: vibrationSettings ?? this.vibrationSettings,
      adsSettings: adsSettings ?? this.adsSettings,
      graphicsSettings: graphicsSettings ?? this.graphicsSettings,
      difficulty: difficulty ?? this.difficulty,
      selectedTheme: selectedTheme ?? this.selectedTheme,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      cloudSaveEnabled: cloudSaveEnabled ?? this.cloudSaveEnabled,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      customSettings: customSettings ?? this.customSettings,
    );
  }
}

class AudioSettings {
  final bool enabled;
  final double volume;
  final double musicVolume;
  final double sfxVolume;

  const AudioSettings({
    required this.enabled,
    required this.volume,
    required this.musicVolume,
    required this.sfxVolume,
  });

  AudioSettings copyWith({
    bool? enabled,
    double? volume,
    double? musicVolume,
    double? sfxVolume,
  }) {
    return AudioSettings(
      enabled: enabled ?? this.enabled,
      volume: volume ?? this.volume,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
    );
  }
}

class VibrationSettings {
  final bool enabled;
  final VibrationIntensity intensity;

  const VibrationSettings({
    required this.enabled,
    required this.intensity,
  });

  VibrationSettings copyWith({
    bool? enabled,
    VibrationIntensity? intensity,
  }) {
    return VibrationSettings(
      enabled: enabled ?? this.enabled,
      intensity: intensity ?? this.intensity,
    );
  }
}

enum VibrationIntensity {
  light,
  medium,
  strong,
}

class AdsSettings {
  final bool enabled;
  final bool showBannerAds;
  final bool showInterstitialAds;
  final bool showRewardedAds;

  const AdsSettings({
    required this.enabled,
    required this.showBannerAds,
    required this.showInterstitialAds,
    required this.showRewardedAds,
  });

  AdsSettings copyWith({
    bool? enabled,
    bool? showBannerAds,
    bool? showInterstitialAds,
    bool? showRewardedAds,
  }) {
    return AdsSettings(
      enabled: enabled ?? this.enabled,
      showBannerAds: showBannerAds ?? this.showBannerAds,
      showInterstitialAds: showInterstitialAds ?? this.showInterstitialAds,
      showRewardedAds: showRewardedAds ?? this.showRewardedAds,
    );
  }
}

class GraphicsSettings {
  final GraphicsQuality quality;
  final bool particleEffects;
  final bool animations;
  final bool shadows;

  const GraphicsSettings({
    required this.quality,
    required this.particleEffects,
    required this.animations,
    required this.shadows,
  });

  GraphicsSettings copyWith({
    GraphicsQuality? quality,
    bool? particleEffects,
    bool? animations,
    bool? shadows,
  }) {
    return GraphicsSettings(
      quality: quality ?? this.quality,
      particleEffects: particleEffects ?? this.particleEffects,
      animations: animations ?? this.animations,
      shadows: shadows ?? this.shadows,
    );
  }
}

enum GraphicsQuality {
  low,
  medium,
  high,
  ultra,
}




