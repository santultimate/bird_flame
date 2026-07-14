import 'package:bird_flame/app/app_nav.dart';
import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/screens/bird_skins_screen.dart';
import 'package:bird_flame/screens/themes_screen.dart';
import 'package:bird_flame/services/ad_manager.dart';
import 'package:bird_flame/services/economy_service.dart';
import 'package:bird_flame/services/iap_service.dart';
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:bird_flame/services/premium_service.dart';
import 'package:flutter/material.dart';

class ShopScreen extends StatefulWidget {
  final PlayerData playerData;
  static const String id = 'shop';

  const ShopScreen({super.key, required this.playerData});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => AppNav.close(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Text(
                    'Boutique',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Game',
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.playerData.coins}',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Power-ups Section
                    _buildSectionTitle('Power-ups'),
                    const SizedBox(height: 16),

                    _buildPowerUpCard(
                      'Ralentissement',
                      'Ralentit le temps pendant 5 secondes',
                      '${PowerUpManager.slowMotionCount}',
                      Economy.powerUpCost,
                      Icons.slow_motion_video,
                      () => _buyPowerUp('slowMotion'),
                    ),

                    _buildPowerUpCard(
                      'Points Doubles',
                      'Double les points pendant 5 secondes',
                      '${PowerUpManager.doublePointsCount}',
                      Economy.powerUpCost,
                      Icons.star,
                      () => _buyPowerUp('doublePoints'),
                    ),

                    _buildPowerUpCard(
                      'Bouclier',
                      'Protège contre une collision',
                      '${PowerUpManager.shieldCount}',
                      Economy.powerUpCost,
                      Icons.shield,
                      () => _buyPowerUp('shield'),
                    ),

                    _buildPowerUpCard(
                      'Réanimation',
                      'Continue après une collision',
                      '${PowerUpManager.reviveCount}',
                      Economy.revivePowerUpCost,
                      Icons.favorite,
                      () => _buyPowerUp('revive'),
                    ),

                    if (!PremiumService.isPremium) _buildAdRewardCard(),

                    const SizedBox(height: 32),

                    // Skins Section
                    _buildSectionTitle('Skins d\'Oiseau'),
                    const SizedBox(height: 16),

                    // Bouton pour accéder aux skins
                    Card(
                      color: Colors.purple[800],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          AppNav.push(
                            context,
                            BirdSkinsScreen(playerData: widget.playerData),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.pets,
                                  color: Colors.white, size: 32),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Skins d\'Oiseaux',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const Text(
                                      'Personnalisez votre oiseau !',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Thèmes Section
                    _buildSectionTitle('Thèmes de Fond'),
                    const SizedBox(height: 16),

                    // Bouton pour accéder aux thèmes
                    Card(
                      color: Colors.blue[800],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          AppNav.push(context, const ThemesScreen());
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.palette,
                                  color: Colors.white, size: 32),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Thèmes de Fond',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const Text(
                                      'Changez l\'apparence du jeu !',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Premium Section
                    _buildSectionTitle('Premium'),
                    const SizedBox(height: 16),

                    if (!PremiumService.isPremium) ...[
                      _buildPremiumCard(),
                    ] else ...[
                      const Card(
                        color: Colors.green,
                        child: ListTile(
                          leading: Icon(Icons.verified, color: Colors.white),
                          title: Text(
                            'Premium actif — sans publicités',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontFamily: 'Game',
      ),
    );
  }

  Widget _buildPowerUpCard(String title, String description, String count,
      int cost, IconData icon, VoidCallback onBuy) {
    return Card(
      color: Colors.grey[800],
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Colors.amber, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
                  ),
                  Text(
                    'Possédé: $count',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onBuy,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              child: Text('$cost 🪙'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard() {
    return Card(
      color: Colors.amber[800],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.workspace_premium,
                    color: Colors.white, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Premium',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Débloque toutes les fonctionnalités',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              '✓ Pas de publicités\n✓ Revive premium gratuit\n✓ Power-ups à -50%\n✓ Soutien au développement',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _buyPremium(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.amber[800],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'RETIRER LES PUBS — ${IapService.displayPrice}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                await IapService.restore(widget.playerData);
                if (mounted) setState(() {});
              },
              child: const Text(
                'Restaurer l\'achat',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _buyPowerUp(String type) async {
    final cost = EconomyService.powerUpCost(type);

    // Premium: power-ups at half price (rounded)
    final finalCost =
        widget.playerData.isPremium ? (cost / 2).ceil() : cost;

    if (widget.playerData.spendCoins(finalCost)) {
      await PowerUpManager.addPowerUp(type, 1);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Power-up acheté avec succès !'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pas assez de pièces'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _buyPremium() async {
    if (widget.playerData.isPremium) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Premium déjà actif')),
      );
      return;
    }

    final ok = await IapService.buyRemoveAds(widget.playerData);
    if (!mounted) return;

    if (ok || widget.playerData.isPremium) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Premium activé — pubs désactivées'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Achat indisponible. Configure le produit '
            'bird_flame_remove_ads dans les stores.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Widget _buildAdRewardCard() {
    final adRewards = AdManager.getAdRewards();

    return Card(
      color: Colors.green[800],
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.play_circle, color: Colors.white, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Regarder une annonce',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    adRewards['description'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _watchRewardedAd(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.green[800],
              ),
              child: const Text('REGARDER'),
            ),
          ],
        ),
      ),
    );
  }

  void _watchRewardedAd() {
    final adRewards = AdManager.getAdRewards();

    AdManager.showRewardedAd(
      onRewarded: () {
        // Donner les pièces adaptatives au joueur
        widget.playerData.addCoins(adRewards['coins']);

        // Afficher un message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Félicitations ! Vous avez gagné ${adRewards['coins']} pièces !'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Force rebuild avec setState
        setState(() {});
      },
      onFailed: () {
        // Afficher un message d'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Annonce non disponible pour le moment'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      },
    );
  }
}
