import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/game/difficulty_manager.dart';
import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/economy_service.dart';
import 'package:bird_flame/services/scoring_service.dart';
import 'package:bird_flame/services/revive_manager.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';

class GameOverScreen extends StatefulWidget {
  final FlutyBirdGame game;
  final VoidCallback? onExitToMenu;
  final VoidCallback? onOpenScores;
  static const String id = 'gameOver';

  const GameOverScreen({
    super.key,
    required this.game,
    this.onExitToMenu,
    this.onOpenScores,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  late PlayerData playerData;
  int currentScore = 0;
  int bestScore = 0;
  bool isNewRecord = false;
  Map<String, dynamic>? gameStats;
  List<String> newAchievements = [];

  @override
  void initState() {
    super.initState();
    playerData = PlayerData();
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Charger les données sauvegardées
    await playerData.loadData();

    currentScore = widget.game.bird.score;
    bestScore = playerData.getBestScore();

    // Vérifier si c'est un nouveau record
    if (currentScore > bestScore) {
      isNewRecord = true;
    }

    // Calculer les statistiques détaillées du jeu
    final bird = widget.game.bird;
    final accuracy =
        bird.pipesPassed > 0 ? bird.perfectPasses / bird.pipesPassed : 0.0;
    final scoreType = ScoringService.determineScoreType(
      accuracy: accuracy,
      streak: 0, // TODO: Implémenter le système de streak
      isPerfect: bird.isPerfectGame,
    );

    // Vérifier les nouveaux achievements
    newAchievements = ScoringService.checkAchievements(
      score: currentScore,
      streak: 0,
      totalGames: playerData.totalGamesPlayed,
      currentAchievements: playerData.achievements,
      isPerfect: bird.isPerfectGame,
    );

    // Ajouter les nouveaux achievements
    for (final achievement in newAchievements) {
      playerData.unlockAchievement(achievement);
    }

    // Ajouter le score à la liste des meilleurs scores
    playerData.addHighScore(currentScore);

    // Mettre à jour le cache de difficulté si nouveau record
    if (currentScore > bestScore) {
      DifficultyManager.updateHighScore(currentScore);
    }

    // Mettre à jour les statistiques
    playerData.updateStatistics(
        currentScore, bird.pipesPassed, bird.gameTime.round());

    // Donner des pièces (économie centralisée)
    final coinsEarned = EconomyService.coinsForRun(
      score: currentScore,
      perfectPasses: bird.perfectPasses,
      newAchievements: newAchievements.length,
    );
    EconomyService.grant(playerData, coinsEarned);

    // Stocker les statistiques du jeu
    gameStats = {
      'pipesPassed': bird.pipesPassed,
      'perfectPasses': bird.perfectPasses,
      'accuracy': accuracy,
      'gameTime': bird.gameTime,
      'scoreType': scoreType,
      'isPerfect': bird.isPerfectGame,
      'newAchievements': newAchievements,
      'coinsEarned': coinsEarned,
    };

    // Afficher l'annonce interstitielle
    await AdManager.incrementGamePlay();

    // Mettre à jour l'interface
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Titre
                  const Text(
                    'GAME OVER',
                    style: TextStyle(
                      fontSize: 40,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Game',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Image Game Over
                  Image.asset(
                    'assets/images/gameover.png',
                    height: 150,
                  ),
                  const SizedBox(height: 20),

                  // Score actuel
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Score: $currentScore',
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Game',
                          ),
                        ),
                        if (gameStats != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            '+${gameStats!['coinsEarned'] ?? 0} pièces',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.amber,
                              fontFamily: 'Game',
                            ),
                          ),
                        ],
                        if (isNewRecord) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.emoji_events,
                                    color: Colors.white, size: 20),
                                SizedBox(width: 5),
                                Text(
                                  'NOUVEAU RECORD !',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    fontFamily: 'Game',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Pièces gagnées
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.amber, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.monetization_on,
                            color: Colors.amber, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          '+$currentScore pièces gagnées !',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Game',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Meilleur score
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    child: Text(
                      'Meilleur Score: ${playerData.getBestScore()}',
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontFamily: 'Game',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Offre de revive (si disponible)
                  if (ReviveManager.canReviveWithPowerUp() ||
                      ReviveManager.canReviveViaAd())
                    _buildReviveOffer(),

                  const SizedBox(height: 20),

                  // Boutons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton(
                        'Rejouer',
                        Icons.refresh,
                        Colors.green,
                        onRestart,
                      ),
                      _buildButton(
                        'Menu',
                        Icons.home,
                        Colors.blue,
                        onMenu,
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton(
                        'Scores',
                        Icons.emoji_events,
                        Colors.orange,
                        onScores,
                      ),
                      _buildButton(
                        'Partager',
                        Icons.share,
                        Colors.purple,
                        onShare,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Game',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onRestart() {
    widget.game.reset();
    widget.game.overlays.remove(GameOverScreen.id);
    widget.game.resumeEngine();
  }

  void onMenu() {
    widget.game.reset();
    widget.game.overlays.remove(GameOverScreen.id);
    widget.onExitToMenu?.call();
  }

  void onScores() {
    widget.onOpenScores?.call();
  }

  void onShare() {
    final String shareText = _generateShareText();
    Share.share(
      shareText,
      subject: 'Mon score dans Bird Flame !',
    );
  }

  Widget _buildReviveOffer() {
    final showPowerUp = ReviveManager.canReviveWithPowerUp();
    final showPremium = ReviveManager.canRevivePremiumFree();
    final showAd = ReviveManager.canReviveViaAd();
    final showCoins = ReviveManager.canReviveWithCoins(playerData);

    if (!showPowerUp && !showPremium && !showAd && !showCoins) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.withOpacity(0.3), Colors.orange.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.red, width: 2),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text(
                'CONTINUER ?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Game',
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (showPremium)
            _reviveButton(
              label: 'Revive Premium (gratuit)',
              icon: Icons.workspace_premium,
              color: Colors.amber,
              onPressed: () {
                if (ReviveManager.revivePremiumFree()) {
                  widget.game.resumeGame();
                }
              },
            ),
          if (showPowerUp)
            _reviveButton(
              label: 'Réanimer (${PowerUpManager.reviveCount}x)',
              icon: Icons.refresh,
              color: Colors.green,
              onPressed: () async {
                final success = await ReviveManager.reviveWithPowerUp();
                if (success) {
                  await PowerUpManager.removePowerUp('revive');
                  widget.game.resumeGame();
                }
              },
            ),
          if (showCoins)
            _reviveButton(
              label: 'Réanimer (${Economy.coinReviveCost} pièces)',
              icon: Icons.monetization_on,
              color: Colors.orange,
              onPressed: () {
                if (ReviveManager.reviveWithCoins(playerData)) {
                  widget.game.resumeGame();
                  setState(() {});
                }
              },
            ),
          if (showAd)
            _reviveButton(
              label: 'Réanimer (Regarder une pub)',
              icon: Icons.videocam,
              color: Colors.purple,
              onPressed: () {
                ReviveManager.reviveViaAd(
                  onRewarded: () => widget.game.resumeGame(),
                  onFailed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pub non disponible pour le moment'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _reviveButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white),
          label: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  String _generateShareText() {
    final StringBuffer text = StringBuffer();
    text.writeln('🎮 Bird Flame - Mon Score !');
    text.writeln('');
    text.writeln('🏆 Score actuel: $currentScore');
    text.writeln('🥇 Meilleur score: ${playerData.getBestScore()}');
    text.writeln('🎯 Parties jouées: ${playerData.getGamesPlayed()}');
    text.writeln('');

    if (isNewRecord) {
      text.writeln('🎉 NOUVEAU RECORD ! 🎉');
      text.writeln('');
    }

    text.writeln('💪 Peux-tu battre mon score ?');
    text.writeln('');
    text.writeln('📱 Télécharge Bird Flame et défie-moi !');

    return text.toString();
  }
}
