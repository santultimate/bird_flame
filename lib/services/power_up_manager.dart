import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Single source of truth for power-up inventory and active effects.
class PowerUpManager {
  // Canonical prefs keys
  static const String _slowMotionKey = 'powerup_slowmotion_count';
  static const String _doublePointsKey = 'powerup_doublepoints_count';
  static const String _shieldKey = 'powerup_shield_count';
  static const String _reviveKey = 'powerup_revive_count';

  // Legacy keys previously used by PlayerData — migrated once on init
  static const String _legacySlowMotionKey = 'slow_motion_count';
  static const String _legacyDoublePointsKey = 'double_points_count';
  static const String _legacyShieldKey = 'shield_count';
  static const String _legacyReviveKey = 'revive_count';

  static bool _isActive = false;
  static String? _activeType;
  static Timer? _timer;
  static int _durationRemaining = 0;

  static int slowMotionCount = 0;
  static int doublePointsCount = 0;
  static int shieldCount = 0;
  static int reviveCount = 0;

  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await _migrateLegacyInventory(prefs);

      slowMotionCount = prefs.getInt(_slowMotionKey) ?? 0;
      doublePointsCount = prefs.getInt(_doublePointsKey) ?? 0;
      shieldCount = prefs.getInt(_shieldKey) ?? 0;
      reviveCount = prefs.getInt(_reviveKey) ?? 0;
    } catch (e) {
      print('Erreur lors de l\'initialisation de PowerUpManager: $e');
    }
  }

  /// Merge legacy PlayerData stocks into canonical keys, then clear legacy.
  static Future<void> _migrateLegacyInventory(SharedPreferences prefs) async {
    Future<void> migrate(String canonical, String legacy) async {
      final legacyValue = prefs.getInt(legacy);
      if (legacyValue == null || legacyValue <= 0) return;

      final current = prefs.getInt(canonical) ?? 0;
      await prefs.setInt(canonical, current + legacyValue);
      await prefs.remove(legacy);
    }

    await migrate(_slowMotionKey, _legacySlowMotionKey);
    await migrate(_doublePointsKey, _legacyDoublePointsKey);
    await migrate(_shieldKey, _legacyShieldKey);
    await migrate(_reviveKey, _legacyReviveKey);
  }

  static Future<void> activate(String type, int duration) async {
    if (_isActive) {
      print('Un power-up est déjà actif');
      return;
    }

    if (!hasPowerUp(type)) {
      print('Power-up $type non disponible (stock: 0)');
      return;
    }

    _isActive = true;
    _activeType = type;
    _durationRemaining = duration;

    await _consumePowerUp(type);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _durationRemaining--;
      if (_durationRemaining <= 0) {
        deactivate();
      }
    });
  }

  static void deactivate() {
    if (_isActive) {
      _isActive = false;
      _activeType = null;
      _durationRemaining = 0;
      _timer?.cancel();
    }
  }

  static double getGameSpeedMultiplier() {
    return _activeType == 'slowMotion' ? 0.5 : 1.0;
  }

  static int getScoreMultiplier() {
    return _activeType == 'doublePoints' ? 2 : 1;
  }

  static bool hasProtection() {
    return _activeType == 'shield';
  }

  static bool hasPowerUp(String type) {
    return getPowerUpCount(type) > 0;
  }

  static int getPowerUpCount(String type) {
    switch (type) {
      case 'slowMotion':
        return slowMotionCount;
      case 'doublePoints':
        return doublePointsCount;
      case 'shield':
        return shieldCount;
      case 'revive':
        return reviveCount;
      default:
        return 0;
    }
  }

  static Future<void> _consumePowerUp(String type) async {
    final prefs = await SharedPreferences.getInstance();

    switch (type) {
      case 'slowMotion':
        slowMotionCount = (slowMotionCount - 1).clamp(0, 999);
        await prefs.setInt(_slowMotionKey, slowMotionCount);
        break;
      case 'doublePoints':
        doublePointsCount = (doublePointsCount - 1).clamp(0, 999);
        await prefs.setInt(_doublePointsKey, doublePointsCount);
        break;
      case 'shield':
        shieldCount = (shieldCount - 1).clamp(0, 999);
        await prefs.setInt(_shieldKey, shieldCount);
        break;
      case 'revive':
        reviveCount = (reviveCount - 1).clamp(0, 999);
        await prefs.setInt(_reviveKey, reviveCount);
        break;
    }
  }

  static Future<void> removePowerUp(String type) async {
    await _consumePowerUp(type);
  }

  static Future<void> addPowerUp(String type, int quantity) async {
    final prefs = await SharedPreferences.getInstance();

    switch (type) {
      case 'slowMotion':
        slowMotionCount += quantity;
        await prefs.setInt(_slowMotionKey, slowMotionCount);
        break;
      case 'doublePoints':
        doublePointsCount += quantity;
        await prefs.setInt(_doublePointsKey, doublePointsCount);
        break;
      case 'shield':
        shieldCount += quantity;
        await prefs.setInt(_shieldKey, shieldCount);
        break;
      case 'revive':
        reviveCount += quantity;
        await prefs.setInt(_reviveKey, reviveCount);
        break;
    }
  }

  static bool get isActive => _isActive;
  static String? get activeType => _activeType;
  static int get durationRemaining => _durationRemaining;

  static void reset() {
    deactivate();
  }
}
