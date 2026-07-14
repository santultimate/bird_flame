import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Single place to read/write premium (remove-ads) and sync ads.
class PremiumService {
  static const _key = 'is_premium';
  static bool _isPremium = false;

  static bool get isPremium => _isPremium;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_key) ?? false;
    AdManager.setAdsEnabled(!_isPremium);
  }

  static Future<void> syncFromPlayerData(PlayerData data) async {
    _isPremium = data.isPremium;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _isPremium);
    AdManager.setAdsEnabled(!_isPremium);
  }

  static Future<void> activate(PlayerData data) async {
    data.isPremium = true;
    await data.savePremiumFlag();
    await syncFromPlayerData(data);
  }
}
