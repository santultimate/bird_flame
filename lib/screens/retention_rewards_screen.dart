import 'package:flutter/material.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/retention_manager.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/app/app_nav.dart';

class RetentionRewardsScreen extends StatefulWidget {
  final PlayerData playerData;

  static const String id = 'retentionRewards';

  const RetentionRewardsScreen({super.key, required this.playerData});

  @override
  State<RetentionRewardsScreen> createState() => _RetentionRewardsScreenState();
}

class _RetentionRewardsScreenState extends State<RetentionRewardsScreen> {
  late List<RetentionReward> availableRewards;

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  void _loadRewards() {
    setState(() {
      availableRewards = RetentionManager.getAvailableRewards();
    });
  }

  Future<void> _claimReward(RetentionReward reward) async {
    // Réclamer la récompense
    final success = await RetentionManager.claimReward(reward.id);
    
    if (!success) {
      // Déjà réclamée
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Récompense déjà réclamée'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Distribuer les récompenses
    if (reward.coins > 0) {
      widget.playerData.addCoins(reward.coins);
    }

    if (reward.powerUp != null) {
      await PowerUpManager.addPowerUp(reward.powerUp!, 1);
    }

    if (reward.skin != null) {
      widget.playerData.unlockSkin(reward.skin!);
    }

    if (reward.theme != null) {
      // TODO: Unlock theme when theme system is implemented
    }

    // Feedback visuel
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${reward.icon} ${reward.title} réclamée !'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // Recharger les récompenses
    _loadRewards();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => AppNav.close(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Récompenses',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Game',
                      ),
                    ),
                  ),
                  const SizedBox(width: 50),
                ],
              ),
            ),

            // Statistiques de rétention
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Vos Statistiques',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Game',
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('🔥', 'Streak', '${RetentionManager.getRetentionStats()['dailyStreak']} jours'),
                      _buildStatItem('⏰', 'Temps', '${RetentionManager.getRetentionStats()['totalPlayTime'] ~/ 60} min'),
                      _buildStatItem('🎯', 'Sessions', '${RetentionManager.getRetentionStats()['sessionsCount']}'),
                    ],
                  ),
                ],
              ),
            ),

            // Liste des récompenses
            Expanded(
              child: availableRewards.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            color: Colors.white70,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucune récompense disponible',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontFamily: 'Game',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Jouez pour débloquer des récompenses !',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 14,
                              fontFamily: 'Game',
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: availableRewards.length,
                      itemBuilder: (context, index) {
                        final reward = availableRewards[index];
                        return _buildRewardCard(reward);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String icon, String label, String value) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Game',
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontFamily: 'Game',
          ),
        ),
      ],
    );
  }

  Widget _buildRewardCard(RetentionReward reward) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.withOpacity(0.3), Colors.orange.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.amber, width: 2),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: Center(
              child: Text(
                reward.icon,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 15),
          
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Game',
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  reward.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontFamily: 'Game',
                  ),
                ),
              ],
            ),
          ),
          
          // Claim button
          ElevatedButton(
            onPressed: () => _claimReward(reward),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'RÉCLAMER',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Game',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

