# 📋 PLAN D'IMPLÉMENTATION BIRD FLAME

**Date de création** : 6 septembre 2025  
**Objectif** : Transformer Bird Flame en jeu production-ready  
**Durée totale** : 6 semaines  
**Version cible** : 3.0.0 (MVP Production)

---

## 🎯 VUE D'ENSEMBLE

### Objectif final
Lancer **Bird Flame v3.0.0** sur Google Play Store et Apple App Store avec :
- ✅ Gameplay complet et fonctionnel
- ✅ Monétisation optimale
- ✅ Rétention maximisée
- ✅ Qualité production (tests, performance)

### Planning global

```
Semaine 1-2: SPRINT 1 - Corrections critiques 🚨
Semaine 3-4: SPRINT 2 - Features core 🎮
Semaine 5-6: SPRINT 3 - Polish & Launch 🚀
```

### Répartition des tâches

| Sprint | Tâches | Jours | Priorité |
|--------|--------|-------|----------|
| **Sprint 1** | Bloquants critiques | 10j | 🔴 CRITIQUE |
| **Sprint 2** | Features core | 10j | 🟡 IMPORTANT |
| **Sprint 3** | Polish & Launch | 10j | 🟢 NICE TO HAVE |

---

## 📅 SPRINT 1 : CORRECTIONS CRITIQUES

**Durée** : 10 jours (2 semaines)  
**Objectif** : Corriger tous les bloquants majeurs  
**Livrables** : Jeu fonctionnel sans bugs critiques

---

### 🔴 JOURS 1-2 : POWER-UPS FUNCIONNELS

#### Tâche 1.1 : Créer PowerUpManager
**Fichier** : `lib/services/power_up_manager.dart`  
**Effort** : 0.5 jour

```dart
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class PowerUpManager {
  static const String _slowMotionKey = 'powerup_slowmotion_count';
  static const String _doublePointsKey = 'powerup_doublepoints_count';
  static const String _shieldKey = 'powerup_shield_count';
  static const String _reviveKey = 'powerup_revive_count';
  
  static bool _isActive = false;
  static String? _activeType;
  static Timer? _timer;
  static int _durationRemaining = 0;
  
  // Counts persistants
  static int slowMotionCount = 0;
  static int doublePointsCount = 0;
  static int shieldCount = 0;
  static int reviveCount = 0;
  
  // Initialiser depuis SharedPreferences
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    slowMotionCount = prefs.getInt(_slowMotionKey) ?? 0;
    doublePointsCount = prefs.getInt(_doublePointsKey) ?? 0;
    shieldCount = prefs.getInt(_shieldKey) ?? 0;
    reviveCount = prefs.getInt(_reviveKey) ?? 0;
  }
  
  // Activer un power-up
  static Future<void> activate(String type, int duration) async {
    if (_isActive) return;
    
    // Vérifier stock
    if (!hasPowerUp(type)) return;
    
    _isActive = true;
    _activeType = type;
    _durationRemaining = duration;
    
    // Décrémenter stock
    _consumePowerUp(type);
    
    // Timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _durationRemaining--;
      if (_durationRemaining <= 0) {
        deactivate();
      }
    });
  }
  
  // Désactiver le power-up actif
  static void deactivate() {
    _isActive = false;
    _activeType = null;
    _durationRemaining = 0;
    _timer?.cancel();
  }
  
  // Multiplicateur de vitesse
  static double getGameSpeedMultiplier() {
    return _activeType == 'slowMotion' ? 0.5 : 1.0;
  }
  
  // Multiplicateur de score
  static int getScoreMultiplier() {
    return _activeType == 'doublePoints' ? 2 : 1;
  }
  
  // Protection
  static bool hasProtection() {
    return _activeType == 'shield';
  }
  
  // Vérifier stock
  static bool hasPowerUp(String type) {
    switch (type) {
      case 'slowMotion': return slowMotionCount > 0;
      case 'doublePoints': return doublePointsCount > 0;
      case 'shield': return shieldCount > 0;
      case 'revive': return reviveCount > 0;
      default: return false;
    }
  }
  
  // Consommer un power-up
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
  
  // Ajouter un power-up (achat)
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
  
  // État actuel
  static bool get isActive => _isActive;
  static String? get activeType => _activeType;
  static int get durationRemaining => _durationRemaining;
}
```

#### Tâche 1.2 : Intégrer dans FlutyBirdGame
**Fichier** : `lib/game/fluty_bird_game.dart`  
**Effort** : 0.5 jour

**Modifications** :
```dart
// Ajouter import
import 'package:bird_flame/services/power_up_manager.dart';

// Dans onLoad()
@override
Future<void> onLoad() async {
  // ... existing code ...
  
  await PowerUpManager.initialize();  // NEW
}

// Dans update()
@override
void update(double dt) {
  super.update(dt);
  interval.update(dt);
  score.text = 'Score: ${bird.score}';
  
  // Appliquer multiplicateurs de power-ups
  final speedMultiplier = PowerUpManager.getGameSpeedMultiplier();
  // TODO: Appliquer au jeu
}
```

#### Tâche 1.3 : Intégrer dans Bird
**Fichier** : `lib/components/bird.dart`  
**Effort** : 0.5 jour

**Modifications** :
```dart
import 'package:bird_flame/services/power_up_manager.dart';

@override
void onCollisionStart(
    Set<Vector2> intersectionPoints, PositionComponent other) {
  super.onCollisionStart(intersectionPoints, other);
  
  // Vérifier shield
  if (PowerUpManager.hasProtection()) {
    PowerUpManager.deactivate();
    AudioManager.playShieldActivation(); // Nouveau son
    return; // Pas de game over
  }
  
  gameOver(); // Game over normal
}
```

#### Tâche 1.4 : Intégrer dans PipeGround
**Fichier** : `lib/components/pipe_group.dart`  
**Effort** : 0.5 jour

**Modifications** :
```dart
void updateScore() {
  final basePoints = 1;
  final multiplier = PowerUpManager.getScoreMultiplier();
  final pointsEarned = (basePoints * multiplier).round();
  
  gameRef.bird.score += pointsEarned;
  // ... rest of code
}
```

#### Tâche 1.5 : UI Power-ups en jeu
**Fichier** : `lib/screens/powerup_overlay.dart` (nouveau)  
**Effort** : 1 jour

```dart
import 'package:bird_flame/services/power_up_manager.dart';
import 'package:flutter/material.dart';

class PowerUpOverlay extends StatelessWidget {
  const PowerUpOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 20,
      child: Column(
        children: [
          _buildPowerUpButton('slowMotion', Icons.slow_motion_video, 'Slow Motion'),
          const SizedBox(height: 10),
          _buildPowerUpButton('doublePoints', Icons.star, '2x Points'),
          const SizedBox(height: 10),
          _buildPowerUpButton('shield', Icons.shield, 'Shield'),
        ],
      ),
    );
  }

  Widget _buildPowerUpButton(String type, IconData icon, String label) {
    return ElevatedButton.icon(
      onPressed: PowerUpManager.hasPowerUp(type)
          ? () => PowerUpManager.activate(type, 5)
          : null,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.withOpacity(0.8),
      ),
    );
  }
}
```

**Checklist** :
- [ ] PowerUpManager créé
- [ ] Intégration FlutyBirdGame
- [ ] Intégration Bird (shield)
- [ ] Intégration PipeGround (double points)
- [ ] UI overlay créée
- [ ] Tests manuels passés

---

### 🔴 JOURS 3-4 : CORRECTIONS ADMOB

#### Tâche 2.1 : Configurer AdMob Production
**Effort** : 2 heures

**Étapes** :
1. Créer compte Google AdMob
2. Créer 3 unités publicitaires :
   - Banner ad
   - Interstitial ad
   - Rewarded ad
3. Obtenir IDs production

#### Tâche 2.2 : Remplacer IDs dans code
**Fichier** : `lib/services/ad_manager.dart`  
**Effort** : 0.5 heure

**Modifications** :
```dart
class AdManager {
  // IDs PRODUCTION (à remplacer)
  static const String _bannerAdUnitId = 'ca-app-pub-XXXXXXXXXX/YYYYYYYYYY';
  static const String _interstitialAdUnitId = 'ca-app-pub-XXXXXXXXXX/ZZZZZZZZZZ';
  static const String _rewardedAdUnitId = 'ca-app-pub-XXXXXXXXXX/WWWWWWWWWW';
  
  // ... rest of code
}
```

#### Tâche 2.3 : Corriger logique interstitielle
**Fichier** : `lib/services/ad_manager.dart`  
**Effort** : 1 jour

**Problème actuel** :
```dart
// Ligne 138-142 : Vérification incomplète
if (_lastAdTime != null) {
  final timeSinceLastAd = DateTime.now().difference(_lastAdTime!).inMinutes;
  if (timeSinceLastAd < 2) return false;
}
```

**Solution** :
```dart
static bool _canShowInterstitial() {
  // Ne pas afficher si pas assez de parties
  if (_gamePlayCount - _lastAdShown < _interstitialFrequency) {
    return false;
  }

  // Ne pas afficher si une publicité a été montrée récemment
  if (_lastAdTime != null) {
    final timeSinceLastAd = DateTime.now().difference(_lastAdTime!);
    if (timeSinceLastAd.inMinutes < 2) {
      return false;
    }
  }

  return true;
}

// Dans incrementGamePlay()
static Future<void> incrementGamePlay() async {
  _gamePlayCount++;

  if (_canShowInterstitial()) {
    final shown = await showInterstitialAd();
    if (shown) {
      _lastAdShown = _gamePlayCount;  // ← CORRECTION
      _lastAdTime = DateTime.now();     // ← CORRECTION
    }
  }
}
```

**Checklist** :
- [ ] Compte AdMob créé
- [ ] IDs production obtenus
- [ ] IDs remplacés dans code
- [ ] Logique interstitielle corrigée
- [ ] Tests en mode test AdMob
- [ ] Tests en mode production (si possible)

---

### 🔴 JOURS 5-6 : DIFFICULTÉS & DÉBLOCAGE

#### Tâche 3.1 : Implémenter déblocage difficultés
**Fichier** : `lib/game/difficulty_manager.dart`  
**Effort** : 1 jour

**Modifications** :
```dart
import 'package:bird_flame/game/player_data.dart';

// Remplacer ligne 82
static bool isDifficultyUnlocked(DifficultyLevel difficulty) {
  final playerData = PlayerData();
  // Charger high score
  final highScore = playerData.highScore;
  
  // Easy et Normal toujours débloqués
  if (difficulty.index <= DifficultyLevel.normal.index) {
    return true;
  }
  
  // Hard : Score >= 50
  if (difficulty == DifficultyLevel.hard) {
    return highScore >= 50;
  }
  
  // Extreme : Score >= 100
  if (difficulty == DifficultyLevel.extreme) {
    return highScore >= 100;
  }
  
  return false;
}
```

#### Tâche 3.2 : UI Badge "Verrouillé"
**Fichier** : `lib/screens/settings_screen.dart`  
**Effort** : 0.5 jour

```dart
Widget _buildDifficultyCard(DifficultyLevel difficulty) {
  final isUnlocked = DifficultyManager.isDifficultyUnlocked(difficulty);
  
  return Card(
    child: ListTile(
      leading: Icon(
        isUnlocked ? Icons.lock_open : Icons.lock,
        color: isUnlocked ? Colors.green : Colors.grey,
      ),
      title: Text(DifficultyManager.getDifficultyName(difficulty)),
      subtitle: Text(DifficultyManager.getDifficultyDescription(difficulty)),
      trailing: !isUnlocked
          ? Chip(
              label: Text(
                'Score ${DifficultyManager.getRequiredScore(difficulty)}',
                style: const TextStyle(fontSize: 10),
              ),
              avatar: const Icon(Icons.stars, size: 16),
            )
          : null,
      onTap: isUnlocked
          ? () => DifficultyManager.setDifficulty(difficulty)
          : null,
    ),
  );
}
```

**Checklist** :
- [ ] Fonction déblocage implémentée
- [ ] UI badge verrouillé
- [ ] Tests avec différents scores
- [ ] Persistance du déblocage

---

### 🔴 JOURS 7-8 : TESTS UNITAIRES

#### Tâche 4.1 : Tests RetentionManager
**Fichier** : `test/services/retention_manager_test.dart`  
**Effort** : 1 jour

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bird_flame/services/retention_manager.dart';

void main() {
  group('RetentionManager', () {
    setUp(() async {
      await RetentionManager.initialize();
    });

    tearDown(() async {
      // Nettoyer données de test
    });

    test('should increment streak correctly', () async {
      // Test
      final beforeStreak = RetentionManager.getDailyStreak();
      await RetentionManager.incrementSession();
      final afterStreak = RetentionManager.getDailyStreak();
      
      expect(afterStreak, greaterThanOrEqualTo(beforeStreak));
    });

    test('should give correct bonuses by level', () {
      final beginnerBonuses = RetentionManager.getLevelBonuses();
      expect(beginnerBonuses['coinMultiplier'], 1.0);
      expect(beginnerBonuses['adCooldown'], 30);
    });

    test('should return available rewards', () {
      final rewards = RetentionManager.getAvailableRewards();
      expect(rewards, isA<List<RetentionReward>>());
    });
  });
}
```

#### Tâche 4.2 : Tests AdManager
**Fichier** : `test/services/ad_manager_test.dart`  
**Effort** : 0.5 jour

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bird_flame/services/ad_manager.dart';

void main() {
  group('AdManager', () {
    test('should calculate correct ad rewards', () {
      final rewards = AdManager.getAdRewards();
      expect(rewards, contains('coins'));
      expect(rewards, contains('description'));
    });

    test('should track game play count', () async {
      final beforeCount = AdManager.gamePlayCount;
      await AdManager.incrementGamePlay();
      final afterCount = AdManager.gamePlayCount;
      
      expect(afterCount, greaterThan(beforeCount));
    });
  });
}
```

#### Tâche 4.3 : Tests PlayerData
**Fichier** : `test/game/player_data_test.dart`  
**Effort** : 0.5 jour

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bird_flame/game/player_data.dart';

void main() {
  group('PlayerData', () {
    late PlayerData playerData;

    setUp(() async {
      playerData = PlayerData();
      await playerData.loadData();
    });

    test('should add coins correctly', () {
      final beforeCoins = playerData.coins;
      playerData.addCoins(100);
      expect(playerData.coins, beforeCoins + 100);
    });

    test('should update high score', () {
      playerData.updateHighScore(50);
      expect(playerData.highScore, 50);
      
      playerData.updateHighScore(30);
      expect(playerData.highScore, 50); // Ne pas diminuer
    });

    test('should unlock skin', () {
      playerData.unlockSkin('golden_bird');
      expect(playerData.unlockedSkins, contains('golden_bird'));
    });
  });
}
```

**Checklist** :
- [ ] Tests RetentionManager (5+ tests)
- [ ] Tests AdManager (3+ tests)
- [ ] Tests PlayerData (5+ tests)
- [ ] Couverture > 60%
- [ ] Tous les tests passent

---

### 🔴 JOURS 9-10 : CORRECTIONS LOGIQUE

#### Tâche 5.1 : Corriger calcul niveau joueur
**Fichier** : `lib/services/retention_manager.dart`  
**Effort** : 0.5 jour

**Problème ligne 243** :
```dart
final score = _dailyStreak * 10 + 
              (_totalPlayTime ~/ 3600) * 5 + 
              _sessionsCount * 2;
```

**Solution** :
```dart
// Pondération plus équilibrée
final score = _dailyStreak * 20 +        // 1 jour = 20 points (plus valorisé)
              (_totalPlayTime ~/ 3600) * 3 +  // 1h = 3 points
              _sessionsCount * 1 +       // 1 session = 1 point
              (_adWatchCount ~/ 5) * 5;  // 5 ads = 5 points bonus
```

#### Tâche 5.2 : Optimiser boutique
**Fichier** : `lib/screens/shop_screen.dart`  
**Effort** : 0.5 jour

**Modifications ligne 176-182** :
```dart
void _buyPowerUp(String type) async {
  if (widget.playerData.spendCoins(Config.powerUpCost)) {
    await PowerUpManager.addPowerUp(type, 1);
    
    // Feedback visuel
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Power-up acheté !'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }
}
```

#### Tâche 5.3 : Nettoyer dépendances
**Fichier** : `pubspec.yaml`  
**Effort** : 2 heures

**Modifications** :
```yaml
dependencies:
  flutter:
    sdk: flutter

  # Game Engine
  cupertino_icons: ^1.0.2
  flame: ^1.2.0
  flame_audio: ^2.1.8
  
  # State Management (GARDER SEULEMENT 1)
  provider: ^6.1.1  # ← SUPPRIMER OU Riverpod
  
  # Persistance (GARDER SEULEMENT SharedPreferences)
  shared_preferences: ^2.2.2
  # hive: ^2.2.3  ← SUPPRIMER
  # hive_flutter: ^1.1.0  ← SUPPRIMER
  # sqflite: ^2.3.0  ← SUPPRIMER
  
  # Réseau & Social
  http: ^1.1.2
  share_plus: ^7.2.1
  url_launcher: ^6.2.2
  
  # UI
  flutter_animate: ^4.5.0
  lottie: ^2.7.0
  
  # Monetization
  google_mobile_ads: ^4.0.0
  
  # Device Features
  vibration: ^3.1.3
  device_info_plus: ^9.1.1
  connectivity_plus: ^5.0.2
  
  # Utils
  intl: ^0.19.0
  path_provider: ^2.1.2
```

**Checklist** :
- [ ] Calcul niveau corrigé
- [ ] Boutique optimisée
- [ ] Dépendances nettoyées
- [ ] `flutter pub get` sans erreurs
- [ ] App compile et fonctionne

---

### ✅ RÉCAPITULATIF SPRINT 1

**Livrables** :
- ✅ Power-ups fonctionnels (slowMotion, doublePoints, shield)
- ✅ IDs AdMob production
- ✅ Logique ads corrigée
- ✅ Déblocage difficultés basé sur score
- ✅ Tests unitaires (RetentionManager, AdManager, PlayerData)
- ✅ Calcul niveau joueur corrigé
- ✅ Dépendances nettoyées

**Critères de succès** :
- 🎯 App compile sans warnings
- 🎯 Tests unitaires 60%+ couverture
- 🎯 Power-ups testés et fonctionnels
- 🎯 Ads en mode production
- 🎯 Aucun bug critique

---

## 📅 SPRINT 2 : FEATURES CORE

**Durée** : 10 jours (2 semaines)  
**Objectif** : Ajouter features essentielles pour rétention  
**Livrables** : Jeu complet avec leaderboard et achievements

---

### 🟡 JOURS 11-13 : SYSTÈME REVIVE

#### Tâche 6.1 : ReviveManager
**Fichier** : `lib/services/revive_manager.dart`  
**Effort** : 1 jour

```dart
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/ad_manager.dart';

class ReviveManager {
  static bool _reviveUsed = false;
  static bool _adRewarded = false;
  
  // Vérifier si revive disponible
  static bool canRevive() {
    final playerData = PlayerData();
    return !_reviveUsed && PowerUpManager.reviveCount > 0;
  }
  
  // Vérifier si revive via pub disponible
  static bool canReviveViaAd() {
    return !_reviveUsed && !_adRewarded;
  }
  
  // Revive avec power-up
  static Future<bool> reviveWithPowerUp() async {
    if (!canRevive()) return false;
    
    if (PowerUpManager.reviveCount > 0) {
      await PowerUpManager._consumePowerUp('revive');
      _reviveUsed = true;
      return true;
    }
    
    return false;
  }
  
  // Revive via pub
  static Future<bool> reviveViaAd({
    required Function() onRewarded,
    required Function() onFailed,
  }) async {
    if (!canReviveViaAd()) return false;
    
    final success = await AdManager.showRewardedAd(
      onRewarded: () {
        _reviveUsed = true;
        _adRewarded = true;
        onRewarded();
      },
      onFailed: onFailed,
    );
    
    return success;
  }
  
  // Reset pour nouvelle partie
  static void reset() {
    _reviveUsed = false;
    _adRewarded = false;
  }
}
```

#### Tâche 6.2 : Intégrer dans GameOver
**Fichier** : `lib/screens/game_over_screen.dart`  
**Effort** : 1 jour

**Modifications** :
```dart
// Ajouter dans build() après "GAME OVER"
if (ReviveManager.canRevive() || ReviveManager.canReviveViaAd())
  _buildReviveOffer(),

// Nouvelle méthode
Widget _buildReviveOffer() {
  return Container(
    padding: EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.amber.withOpacity(0.2),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.amber, width: 2),
    ),
    child: Column(
      children: [
        Text('💪 CONTINUER ?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        if (ReviveManager.canRevive())
          ElevatedButton.icon(
            onPressed: () async {
              final success = await ReviveManager.reviveWithPowerUp();
              if (success) {
                onRestart(); // Redémarrer partie
              }
            },
            icon: Icon(Icons.refresh),
            label: Text('Réanimer (Power-up)'),
          ),
        if (ReviveManager.canReviveViaAd())
          ElevatedButton.icon(
            onPressed: () async {
              final success = await ReviveManager.reviveViaAd(
                onRewarded: () => onRestart(),
                onFailed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Échec du revive')),
                ),
              );
            },
            icon: Icon(Icons.videocam),
            label: Text('Réanimer (Pub)'),
          ),
      ],
    ),
  );
}
```

#### Tâche 6.3 : Reset au début partie
**Fichier** : `lib/game/fluty_bird_game.dart`  
**Effort** : 0.5 jour

**Modifications** :
```dart
import 'package:bird_flame/services/revive_manager.dart';

void reset() {
  // ... existing code ...
  
  ReviveManager.reset(); // NEW
}
```

**Checklist** :
- [ ] ReviveManager créé
- [ ] UI GameOver mise à jour
- [ ] Reset fonctionnel
- [ ] Tests manuels passés

---

### 🟡 JOURS 14-15 : LEADERBOARD LOCAL

#### Tâche 7.1 : Écran Leaderboard
**Fichier** : `lib/screens/leaderboard_screen.dart` (nouveau)  
**Effort** : 1.5 jour

```dart
import 'package:bird_flame/game/player_data.dart';
import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  static const String id = 'leaderboard';
  
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playerData = PlayerData();
    final topScores = playerData.getHighScores();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('🏆 Leaderboard'),
      ),
      body: ListView.builder(
        itemCount: topScores.length,
        itemBuilder: (context, index) {
          final score = topScores[index];
          final isFirst = index == 0;
          
          return Card(
            color: isFirst ? Colors.amber.withOpacity(0.2) : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isFirst ? Colors.amber : Colors.grey,
                child: Text('${index + 1}', style: TextStyle(
                  fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                )),
              ),
              title: Text(
                '$score points',
                style: TextStyle(
                  fontSize: isFirst ? 24 : 18,
                  fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isFirst 
                  ? Icon(Icons.emoji_events, color: Colors.amber, size: 30)
                  : null,
            ),
          );
        },
      ),
    );
  }
}
```

#### Tâche 7.2 : Intégrer dans main.dart
**Fichier** : `lib/main.dart`  
**Effort** : 0.5 heure

**Modifications** :
```dart
import 'package:bird_flame/screens/leaderboard_screen.dart';

// Dans overlayBuilderMap
'leaderboard': (context, _) => LeaderboardScreen(),
```

**Checklist** :
- [ ] LeaderboardScreen créé
- [ ] Intégré dans navigation
- [ ] UI testée et élégante
- [ ] Top 10 affiché correctement

---

### 🟡 JOURS 16-17 : ACHIEVEMENTS UI

#### Tâche 8.1 : Écran Achievements
**Fichier** : `lib/screens/achievements_screen.dart` (nouveau)  
**Effort** : 1 jour

```dart
import 'package:bird_flame/game/player_data.dart';
import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  static const String id = 'achievements';
  
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playerData = PlayerData();
    
    final achievements = [
      Achievement(id: 'first_10', title: 'Premier 10', description: 'Score 10 points', icon: '🎯', requirement: 10),
      Achievement(id: 'first_25', title: 'Premier 25', description: 'Score 25 points', icon: '🏅', requirement: 25),
      Achievement(id: 'first_50', title: 'Premier 50', description: 'Score 50 points', icon: '🎖️', requirement: 50),
      Achievement(id: 'first_100', title: 'Premier 100', description: 'Score 100 points', icon: '🏆', requirement: 100),
      Achievement(id: 'perfect_game', title: 'Partie Parfaite', description: 'Passage parfait tout le temps', icon: '⭐', requirement: 0),
      // ... plus d'achievements
    ];
    
    return Scaffold(
      appBar: AppBar(title: Text('⭐ Achievements')),
      body: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: achievements.length,
        itemBuilder: (context, index) {
          final achievement = achievements[index];
          final isUnlocked = playerData.achievements.contains(achievement.id);
          
          return Card(
            color: isUnlocked ? Colors.amber.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(achievement.icon, style: TextStyle(fontSize: 50)),
                Text(
                  achievement.title,
                  style: TextStyle(
                    fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                Text(achievement.description, style: TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requirement;
  
  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requirement,
  });
}
```

**Checklist** :
- [ ] AchievementsScreen créé
- [ ] Grid d'achievements élégant
- [ ] État verrouillé/débloqué visible
- [ ] Intégré dans navigation

---

### 🟡 JOURS 18-19 : POLISH & OPTIMISATIONS

#### Tâche 9.1 : Corriger bugs mineurs
**Fichier** : Divers  
**Effort** : 1 jour

**Liste des corrections** :
- [ ] Threading bugs (si présents)
- [ ] Memory leaks
- [ ] Performance issues
- [ ] UI glitches

#### Tâche 9.2 : Optimisations performance
**Fichier** : `lib/components/`  
**Effort** : 1 jour

**Optimisations** :
- [ ] Pooling des objets pipe
- [ ] Préchargement des assets
- [ ] Réduction appels update()
- [ ] Optimisation collisions

**Checklist** :
- [ ] Profiling effectué
- [ ] FPS constant 60
- [ ] Pas de lags visibles

---

### ✅ RÉCAPITULATIF SPRINT 2

**Livrables** :
- ✅ Système Revive fonctionnel
- ✅ Leaderboard local
- ✅ Achievements UI complète
- ✅ Optimisations performance
- ✅ Bug fixes mineurs

**Critères de succès** :
- 🎯 Features testées et fonctionnelles
- 🎯 Performance 60 FPS
- 🎯 Aucun bug majeur

---

## 📅 SPRINT 3 : POLISH & LAUNCH

**Durée** : 10 jours (2 semaines)  
**Objectif** : Finaliser et lancer le jeu  
**Livrables** : Jeu production-ready prêt pour stores

---

### 🟢 JOURS 21-23 : FEATURES BONUS

#### Tâche 10.1 : Daily Challenge
**Effort** : 2 jours

**Fichier** : `lib/services/daily_challenge_manager.dart`

```dart
class DailyChallengeManager {
  static const String _lastChallengeKey = 'last_challenge_date';
  static const String _challengeCompletedKey = 'challenge_completed';
  
  static DateTime? _lastChallengeDate;
  static bool _completed = false;
  
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final lastChallengeString = prefs.getString(_lastChallengeKey);
    
    if (lastChallengeString != null) {
      _lastChallengeDate = DateTime.parse(lastChallengeString);
    }
    
    _completed = prefs.getBool(_challengeCompletedKey) ?? false;
    
    await _checkNewChallenge();
  }
  
  static Future<void> _checkNewChallenge() async {
    final today = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    
    // Nouveau challenge si changement de jour
    if (_lastChallengeDate == null || 
        !isSameDay(_lastChallengeDate!, today)) {
      _lastChallengeDate = today;
      _completed = false;
      
      await prefs.setString(_lastChallengeKey, today.toIso8601String());
      await prefs.setBool(_challengeCompletedKey, false);
    }
  }
  
  static bool isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && 
           d1.month == d2.month && 
           d1.day == d2.day;
  }
  
  // Défi du jour (exemple)
  static Map<String, dynamic> getTodayChallenge() {
    // Calculer seed basé sur date
    final seed = DateTime.now().day * 31 + DateTime.now().month;
    final scoreGoal = 20 + (seed % 50); // 20-70 points
    
    return {
      'title': 'Daily Challenge',
      'description': 'Score $scoreGoal points',
      'goal': scoreGoal,
      'reward': 100,
      'completed': _completed,
    };
  }
  
  static Future<void> completeChallenge() async {
    _completed = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_challengeCompletedKey, true);
  }
  
  static bool isCompleted() => _completed;
}
```

#### Tâche 10.2 : Effets de particules
**Effort** : 1 jour

**Fichier** : `lib/widgets/particle_effects.dart` (déjà présent, à enrichir)

```dart
// Ajouter explosion on collision
class ExplosionParticle extends Component {
  // ... code explosion
}

// Ajouter étoiles on pipe pass
class StarParticle extends Component {
  // ... code étoiles
}
```

**Checklist** :
- [ ] Daily Challenge implémenté
- [ ] UI challenge ajoutée
- [ ] Effets particules ajoutés
- [ ] Tests passés

---

### 🟢 JOURS 24-26 : PRÉPARATION STORES

#### Tâche 11.1 : Assets store
**Effort** : 1 jour

**Nécessaires** :
- [ ] Icône 1024x1024 (toutes plateformes)
- [ ] Feature graphic 1024x500 (Android)
- [ ] Screenshots (5-8 par plateforme)
  - Android : 16:9 ou 9:16
  - iOS : 6.7", 6.5", 5.5"
- [ ] Promo video (optionnel)
- [ ] Privacy policy URL

#### Tâche 11.2 : Privacy Policy
**Effort** : 0.5 jour

**Contenu nécessaire** :
- Données collectées (AdMob)
- Cookies/analytics
- Partage de données
- Droits utilisateur

**Générer via** : https://www.privacypolicygenerator.info/

#### Tâche 11.3 : Store listings
**Effort** : 1 jour

**Android (Google Play Console)** :
- Titre (max 50 chars)
- Courte description (max 80 chars)
- Longue description (max 4000 chars)
- Catégories
- Prix
- Audience

**iOS (App Store Connect)** :
- Nom (max 30 chars)
- Sous-titre
- Description
- Mots-clés
- Catégories
- Prix

**Checklist** :
- [ ] Assets créés
- [ ] Privacy policy en ligne
- [ ] Listing Android préparé
- [ ] Listing iOS préparé

---

### 🟢 JOURS 27-28 : TESTING FINAL

#### Tâche 12.1 : Tests internes
**Effort** : 1 jour

**Checklist** :
- [ ] Parcours utilisateur complet
- [ ] Toutes difficultés testées
- [ ] Tous power-ups fonctionnels
- [ ] Ads testées (mode test + prod)
- [ ] Achat boutique testé
- [ ] Revive testé
- [ ] Leaderboard testé
- [ ] Achievements testés

#### Tâche 12.2 : Tests bêta
**Effort** : 1 jour

**Android** :
- [ ] Internal testing Google Play
- [ ] Beta testing (20+ testeurs)
- [ ] Feedback collecté

**iOS** :
- [ ] TestFlight beta
- [ ] Beta testing (20+ testeurs)
- [ ] Feedback collecté

**Checklist** :
- [ ] 100% fonctionnalités testées
- [ ] Bugs critiques corrigés
- [ ] Avis moyens 4.0+ / 5

---

### 🟢 JOURS 29-30 : LANCEMENT

#### Tâche 13.1 : Builds production
**Effort** : 0.5 jour

**Android** :
```bash
flutter build appbundle --release
# Uploader AAB vers Google Play Console
```

**iOS** :
```bash
flutter build ipa --release
# Uploader IPA vers App Store Connect
```

#### Tâche 13.2 : Submission stores
**Effort** : 0.5 jour

**Checklist** :
- [ ] AAB uploadé Google Play
- [ ] IPA uploadé App Store
- [ ] Soumission validée
- [ ] Statut : "En attente de review"

#### Tâche 13.3 : Post-lancement
**Effort** : 1 jour (ongoing)

**Actions** :
- [ ] Surveiller reviews
- [ ] Collecter analytics
- [ ] Répondre aux users
- [ ] Préparer patchs

**Checklist** :
- [ ] Monitoring setup
- [ ] Analytics tracking
- [ ] Support ready

---

### ✅ RÉCAPITULATIF SPRINT 3

**Livrables** :
- ✅ Daily Challenge
- ✅ Effets de particules
- ✅ Assets stores
- ✅ Privacy policy
- ✅ Listings stores
- ✅ Tests complets
- ✅ Builds production
- ✅ Soumission stores

**Critères de succès** :
- 🎯 Jeu dans stores
- 🎯 Avis 4.0+ / 5
- 🎯 Aucun crash reporté
- 🎯 Monétisation active

---

## 📊 SUIVI DES TÂCHES

### Template de suivi quotidien

| Date | Tâche | Statut | Blocages | Notes |
|------|-------|--------|----------|-------|
| J1 | PowerUpManager | 🔄 | - | - |
| J2 | Intégration power-ups | 🔄 | - | - |
| ... | ... | ... | ... | ... |

**Légende** :
- 🔄 En cours
- ✅ Terminé
- ❌ Bloqué
- ⏳ Reporté

---

## 🎯 MÉTRIQUES DE SUCCÈS

### Technique
- ✅ Compilation sans warnings
- ✅ Tests unitaires 60%+ couverture
- ✅ Performance 60 FPS
- ✅ Aucun crash critique

### Business
- 🎯 Download count > 1000 (Semaine 1)
- 🎯 Rating > 4.0/5
- 🎯 Retention D1 > 40%
- 🎯 ARPU > $0.10

### Traction
- 🎯 Reviews > 50 (Mois 1)
- 🎯 Daily Active Users > 500
- 🎯 Ad impressions > 5000/jour

---

## 🚨 GESTION DES RISQUES

### Risques identifiés

| Risque | Probabilité | Impact | Mitigation |
|--------|-------------|--------|------------|
| Rejet stores | Moyenne | Élevé | Respecter guidelines |
| Bugs critiques | Faible | Élevé | Tests intensifs |
| Performance iOS | Moyenne | Moyen | Optimisations |
| Vider AdMob | Faible | Faible | Monitorer réserve |

---

## 📞 CONTACTS & RESSOURCES

### Ressources utiles
- **Flame Docs** : https://docs.flame-engine.org/
- **AdMob Docs** : https://developers.google.com/admob
- **Flutter Docs** : https://flutter.dev/docs
- **Google Play** : https://play.google.com/console
- **App Store** : https://appstoreconnect.apple.com

### Tools
- **Lottie** : https://lottiefiles.com/
- **Privacy Policy** : https://www.privacypolicygenerator.info/
- **App Icons** : https://appicon.co/

---

## ✅ CHECKLIST FINALE DE LANCEMENT

### Technique
- [ ] Code versionné et tagué (v3.0.0)
- [ ] Build production Android validé
- [ ] Build production iOS validé
- [ ] Tests unitaires passent
- [ ] Tests d'intégration passent
- [ ] Performance validée
- [ ] Pas de crash connu

### Content
- [ ] Icône 1024x1024
- [ ] Feature graphic
- [ ] Screenshots (5+)
- [ ] Store listings complets
- [ ] Privacy policy en ligne
- [ ] Support email configuré

### Business
- [ ] AdMob configuré (prod)
- [ ] Analytics configurés
- [ ] Monetization testée
- [ ] Testeurs bêta ok

### Stores
- [ ] Google Play soumis
- [ ] App Store soumis
- [ ] Review timelines connus

---

**FIN DU PLAN D'IMPLÉMENTATION**

*Document créé le 6 septembre 2025*  
*Version : 1.0*  
*Auteur : Auto (AI Coding Assistant)*

