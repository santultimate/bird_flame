import 'package:flutter/material.dart';
import 'package:bird_flame/game/bird_skins.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/app/app_nav.dart';

class BirdSkinsScreen extends StatefulWidget {
  final FlutyBirdGame? game;
  final PlayerData playerData;

  const BirdSkinsScreen({
    super.key,
    this.game,
    required this.playerData,
  });

  static const String id = 'birdSkinsScreen';

  @override
  State<BirdSkinsScreen> createState() => _BirdSkinsScreenState();
}

class _BirdSkinsScreenState extends State<BirdSkinsScreen> {
  BirdSkin selectedSkin = BirdSkinManager.selectedSkin;

  @override
  void initState() {
    super.initState();
    selectedSkin = BirdSkinManager.selectedSkin;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => AppNav.close(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'Skins d\'Oiseaux',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Game',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber[700],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.playerData.coins}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Aperçu de l'oiseau sélectionné
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Aperçu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[700],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.flutter_dash,
                                size: 50,
                                color: Color(BirdSkinManager.getSkinInfo(selectedSkin).color),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            BirdSkinManager.getSkinInfo(selectedSkin).name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            BirdSkinManager.getSkinInfo(selectedSkin).description,
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Liste des skins
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: BirdSkin.values.length,
                        itemBuilder: (context, index) {
                          final skin = BirdSkin.values[index];
                          final skinInfo = BirdSkinManager.getSkinInfo(skin);
                          final isUnlocked = BirdSkinManager.isSkinUnlocked(skin);
                          final isSelected = selectedSkin == skin;

                          return GestureDetector(
                            onTap: () => _onSkinTap(skin, skinInfo),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.blue[700] : Colors.grey[800],
                                borderRadius: BorderRadius.circular(15),
                                border: isSelected
                                    ? Border.all(color: Colors.white, width: 2)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Icône de l'oiseau
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[700],
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.flutter_dash,
                                        size: 40,
                                        color: Color(skinInfo.color),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  
                                  // Nom du skin
                                  Text(
                                    skinInfo.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  
                                  const SizedBox(height: 4),
                                  
                                  // Prix ou statut
                                  if (!isUnlocked) ...[
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.monetization_on,
                                          color: Colors.amber[400],
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${skinInfo.price}',
                                          style: TextStyle(
                                            color: Colors.amber[400],
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (skinInfo.isPremium) ...[
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.purple[700],
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'PREMIUM',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 8,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ] else ...[
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 16,
                                      )
                                    else
                                      const Icon(
                                        Icons.lock_open,
                                        color: Colors.green,
                                        size: 16,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSkinTap(BirdSkin skin, BirdSkinInfo skinInfo) {
    if (BirdSkinManager.isSkinUnlocked(skin)) {
      // Sélectionner le skin
      setState(() {
        selectedSkin = skin;
      });
      BirdSkinManager.setSelectedSkin(skin);
      widget.game?.bird.changeSkin(skin);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Skin ${skinInfo.name} sélectionné !'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Acheter le skin
      _showPurchaseDialog(skin, skinInfo);
    }
  }

  void _showPurchaseDialog(BirdSkin skin, BirdSkinInfo skinInfo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          'Acheter ${skinInfo.name}',
          style: const TextStyle(color: Colors.white, fontFamily: 'Game'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              skinInfo.description,
              style: const TextStyle(color: Colors.white70, fontFamily: 'Game'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monetization_on, color: Colors.amber[400]),
                const SizedBox(width: 8),
                Text(
                  '${skinInfo.price} pièces',
                  style: TextStyle(
                    color: Colors.amber[400],
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Vos pièces: ${widget.playerData.coins}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _purchaseSkin(skin, skinInfo);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.playerData.coins >= skinInfo.price
                  ? Colors.green
                  : Colors.grey,
            ),
            child: Text(
              widget.playerData.coins >= skinInfo.price ? 'Acheter' : 'Pièces insuffisantes',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _purchaseSkin(BirdSkin skin, BirdSkinInfo skinInfo) {
    if (widget.playerData.coins >= skinInfo.price) {
      widget.playerData.spendCoins(skinInfo.price);
      BirdSkinManager.unlockSkin(skin);
      
      setState(() {
        selectedSkin = skin;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${skinInfo.name} acheté et équipé !'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pièces insuffisantes !'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}





