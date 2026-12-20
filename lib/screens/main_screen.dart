import 'package:bird_flame/app/app_nav.dart';
import 'package:bird_flame/app/app_scope.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/screens/about_screen.dart';
import 'package:bird_flame/screens/play_screen.dart';
import 'package:bird_flame/screens/retention_rewards_screen.dart';
import 'package:bird_flame/screens/scores_screen.dart';
import 'package:bird_flame/screens/settings_screen.dart';
import 'package:bird_flame/screens/shop_screen.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:bird_flame/widgets/onboarding_overlay.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  static const String id = 'mainMenu';

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  int availableRewards = 0;

  PlayerData get playerData => AppScope.player(context);

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    AdManager.ready.addListener(_onAdsReady);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshRewards();
        WelcomeDialog.showIfNeeded(context);
      }
    });
  }

  Future<void> _refreshRewards() async {
    await playerData.loadData();
    final rewards = RetentionManager.getAvailableRewards();
    if (mounted) {
      setState(() => availableRewards = rewards.length);
    }
  }

  void _onAdsReady() {
    if (AdManager.ready.value && _bannerAd == null) _loadBannerAd();
  }

  void _loadBannerAd() {
    if (AdManager.isEnabled && _bannerAd == null) {
      _bannerAd = AdManager.createBannerAd();
      _bannerAd!.load().then((_) {
        if (mounted) {
          setState(() => _isBannerAdLoaded = true);
        }
      });
    }
  }

  @override
  void dispose() {
    AdManager.ready.removeListener(_onAdsReady);
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/menu.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMenuButton(
                      'Scores',
                      Icons.emoji_events,
                      Colors.orange,
                      () => AppNav.push(context, const ScoresScreen()),
                    ),
                    Row(
                      children: [
                        _buildMiniIconButton(
                          Icons.shopping_cart,
                          Colors.purple,
                          () => AppNav.push(
                            context,
                            ShopScreen(playerData: playerData),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildMiniIconButton(
                          Icons.info_outline,
                          Colors.orange,
                          () => AppNav.push(context, const AboutScreen()),
                        ),
                        const SizedBox(width: 12),
                        _buildMenuButton(
                          'Paramètres',
                          Icons.settings,
                          Colors.blue,
                          () => AppNav.push(context, const SettingsScreen()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Center(
                child: Image.asset(
                  'assets/images/message2.png',
                  width: 240,
                  height: 360,
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Jouer',
                      child: _buildMainButton(
                        'JOUER',
                        Colors.green,
                        () async {
                          await AppNav.push(
                            context,
                            PlayScreen(playerData: playerData),
                          );
                          await _refreshRewards();
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildRewardsButton(),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              if (_isBannerAdLoaded && _bannerAd != null)
                SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Game',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainButton(String title, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Game',
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 3,
                offset: const Offset(2, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardsButton() {
    return Stack(
      children: [
        _buildMainButton(
          'RÉCOMPENSES',
          Colors.amber,
          () async {
            await AppNav.push(
              context,
              RetentionRewardsScreen(playerData: playerData),
            );
            await _refreshRewards();
          },
        ),
        if (availableRewards > 0)
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$availableRewards',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMiniIconButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
