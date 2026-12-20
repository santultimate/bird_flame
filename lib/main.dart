import 'package:bird_flame/app/bird_flame_app.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/iap_service.dart';
import 'package:bird_flame/services/onboarding_service.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/premium_service.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:bird_flame/services/theme_assets_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge (défaut Android 15+) — compatibilité rétro avec SystemUiMode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await ThemeAssetsManager.initialize();
  await RetentionManager.initialize();
  await PowerUpManager.initialize();
  await PremiumService.initialize();
  await OnboardingService.initialize();
  await AdManager.initialize();

  final playerData = PlayerData();
  await playerData.loadData();
  await PremiumService.syncFromPlayerData(playerData);
  await IapService.initialize(playerData: playerData);

  runApp(BirdFlameApp(playerData: playerData));
}
