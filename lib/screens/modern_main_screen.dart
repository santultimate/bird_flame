import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bird_flame/core/app_state.dart';
import 'package:bird_flame/widgets/animated_button.dart';
import 'package:bird_flame/widgets/particle_effects.dart';
import 'package:bird_flame/models/player_profile.dart';
import 'package:bird_flame/services/analytics_service.dart';
import 'package:bird_flame/services/cloud_save_service.dart';

class ModernMainScreen extends ConsumerStatefulWidget {
  final VoidCallback onStartGame;
  static const String id = 'modernMainMenu';

  const ModernMainScreen({
    super.key,
    required this.onStartGame,
  });

  @override
  ConsumerState<ModernMainScreen> createState() => _ModernMainScreenState();
}

class _ModernMainScreenState extends ConsumerState<ModernMainScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _titleController;
  late AnimationController _buttonController;
  late Animation<double> _titleAnimation;
  late Animation<double> _buttonAnimation;
  late Animation<Offset> _backgroundAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadPlayerData();
    _trackScreenView();
  }

  void _initializeAnimations() {
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    );
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleController,
      curve: Curves.elasticOut,
    ));

    _buttonAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeOutBack,
    ));

    _backgroundAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(-0.1, -0.1),
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.linear,
    ));

    _backgroundController.repeat(reverse: true);
    _titleController.forward();
    _buttonController.forward();
  }

  Future<void> _loadPlayerData() async {
    final playerProfile = await CloudSaveService.loadPlayerProfile();

    if (playerProfile != null) {
      // TODO: Update player profile through the notifier
      // This requires proper notifier methods to be implemented
    }
  }

  void _trackScreenView() {
    AnalyticsService.logScreenView('main_menu');
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _titleController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerProfile = ref.watch(playerProfileProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade900,
              Colors.purple.shade900,
              Colors.indigo.shade900,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated Background
            AnimatedBuilder(
              animation: _backgroundAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    _backgroundAnimation.value.dx * 50,
                    _backgroundAnimation.value.dy * 50,
                  ),
                  child: const StarField(
                    starCount: 150,
                    starColor: Colors.white,
                  ),
                );
              },
            ),

            // Main Content
            SafeArea(
              child: Column(
                children: [
                  // Header with Player Info
                  _buildHeader(playerProfile),

                  // Game Title
                  Expanded(
                    flex: 2,
                    child: _buildTitle(),
                  ),

                  // Main Menu Buttons
                  Expanded(
                    flex: 3,
                    child: _buildMenuButtons(),
                  ),

                  // Footer with Stats
                  _buildFooter(playerProfile),
                ],
              ),
            ),

            // Particle Effects
            if (playerProfile.isPremium)
              const Positioned(
                top: 100,
                left: 50,
                child: ParticleSystem(
                  particleCount: 10,
                  particleColor: Colors.amber,
                  startPosition: Offset(0, 0),
                  endPosition: Offset(0, -50),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(PlayerProfile playerProfile) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Player Level and Coins
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Niveau ${playerProfile.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${playerProfile.coins}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Settings Button
          AnimatedIconButton(
            icon: Icons.settings,
            onPressed: () => _navigateToSettings(),
            backgroundColor: Colors.white.withOpacity(0.2),
            iconColor: Colors.white,
            size: 40,
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _titleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _titleAnimation.value,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Game Logo/Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.amber, Colors.orange],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.flight,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Game Title
              Text(
                'FLAPPY BIRD',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Game',
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Édition Pro',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                  fontFamily: 'Game',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuButtons() {
    return AnimatedBuilder(
      animation: _buttonAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _buttonAnimation.value,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Play Button
                AnimatedButton(
                  text: 'JOUER',
                  icon: Icons.play_arrow,
                  onPressed: _startGame,
                  backgroundColor: Colors.green,
                  width: double.infinity,
                  height: 60,
                ),
                const SizedBox(height: 16),

                // Row of Secondary Buttons
                Row(
                  children: [
                    Expanded(
                      child: AnimatedButton(
                        text: 'SCORES',
                        icon: Icons.leaderboard,
                        onPressed: () => _navigateToScores(),
                        backgroundColor: Colors.blue,
                        height: 50,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedButton(
                        text: 'BOUTIQUE',
                        icon: Icons.shopping_cart,
                        onPressed: () => _navigateToShop(),
                        backgroundColor: Colors.purple,
                        height: 50,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Row of Tertiary Buttons
                Row(
                  children: [
                    Expanded(
                      child: AnimatedButton(
                        text: 'THÈMES',
                        icon: Icons.palette,
                        onPressed: () => _navigateToThemes(),
                        backgroundColor: Colors.orange,
                        height: 50,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedButton(
                        text: 'À PROPOS',
                        icon: Icons.info,
                        onPressed: () => _navigateToAbout(),
                        backgroundColor: Colors.teal,
                        height: 50,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(PlayerProfile playerProfile) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            icon: Icons.emoji_events,
            label: 'Meilleur Score',
            value: '${playerProfile.highScore}',
            color: Colors.amber,
          ),
          _buildStatItem(
            icon: Icons.games,
            label: 'Parties Jouées',
            value: '${playerProfile.gamesPlayed}',
            color: Colors.blue,
          ),
          _buildStatItem(
            icon: Icons.timer,
            label: 'Temps de Jeu',
            value: playerProfile.formattedTotalPlayTime,
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  void _startGame() {
    final playerProfile = ref.read(playerProfileProvider);

    AnalyticsService.logGameStart(
      difficulty: playerProfile.preferredDifficulty,
      selectedSkin: playerProfile.selectedSkin,
    );

    widget.onStartGame();
  }

  void _navigateToSettings() {
    // TODO: Navigate to settings screen
  }

  void _navigateToScores() {
    // TODO: Navigate to scores screen
  }

  void _navigateToShop() {
    // TODO: Navigate to shop screen
  }

  void _navigateToThemes() {
    // TODO: Navigate to themes screen
  }

  void _navigateToAbout() {
    // TODO: Navigate to about screen
  }
}
