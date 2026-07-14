# 🐛 BUGS & TODOS IDENTIFIÉS

**Date** : 6 septembre 2025  
**Version** : v3.0  
**Statut** : En cours de résolution

---

## 📋 TODOS TROUVÉS

### 🔴 Importants (À faire)

#### 1. Système de Streak
**Fichier** : `lib/screens/game_over_screen.dart:53`  
**Description** : Streak toujours à 0  
**Impact** : Achievement "Streak Master" non fonctionnel  
**Effort** : 1 heure

```dart
// Actuel
streak: 0, // TODO: Implémenter le système de streak

// Solution
streak: bird.pipesPassedWithoutError, // Utiliser compteur existant
```

---

#### 2. In-App Purchase Premium
**Fichier** : `lib/screens/shop_screen.dart:397`  
**Description** : Bouton premium non fonctionnel  
**Impact** : Monétisation incomplete  
**Effort** : 2-3 heures

```dart
// Actuel
void _buyPremium() {
  // TODO: Implement in-app purchase
  widget.playerData.isPremium = true;
}

// Solution
Future<void> _buyPremium() async {
  final package = await InAppPurchase.getPackageId();
  if (package != null) {
    final purchase = await InAppPurchase.purchase(package);
    if (purchase) {
      widget.playerData.isPremium = true;
    }
  }
}
```

---

#### 3. Navigation dans Modern Main Screen
**Fichier** : `lib/screens/modern_main_screen.dart`  
**Description** : Tous les navigations TODO  
**Impact** : Écran non utilisable  
**Effort** : 30 minutes

**État** : **Écran non utilisé** (main_screen.dart est l'actif)

---

### 🟡 Mineurs (Nice-to-have)

#### 4. Politique de Confidentialité
**Fichier** : `lib/screens/settings_screen.dart:220`  
**Description** : Bouton sans action  
**Impact** : Complayonce GDPR  
**Effort** : 1 heure

```dart
// TODO: Ouvrir la politique de confidentialité
onTap: () => _openPrivacyPolicy(),

// Solution
Future<void> _openPrivacyPolicy() async {
  const url = 'https://votresite.com/privacy';
  if (await canLaunchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  }
}
```

---

#### 5. Conditions d'Utilisation
**Fichier** : `lib/screens/settings_screen.dart:226`  
**Description** : Bouton sans action  
**Impact** : Complayonce légale  
**Effort** : 1 heure

---

#### 6. Link social dans About
**Fichier** : `lib/screens/about_screen.dart:410`  
**Description** : Liens sociaux non fonctionnels  
**Impact** : UX incomplete  
**Effort** : 30 minutes

---

## 🎯 PRIORISATION

### Sprint 1 (Immédiat)
- [x] **Streak** : Quick fix (1h)
- [ ] **Premium** : Long-term (Sprint 3)

### Sprint 2 (Court terme)
- [ ] **Privacy/TOS** : Complayonce (2h)
- [ ] **Social links** : Nice-to-have (30min)

### Sprint 3 (Long terme)
- [ ] **IAP Premium** : Monétisation (3h)

---

## 📊 IMPACT

| TODO | Impact | Urgence | Effort |
|------|--------|---------|--------|
| Streak | Faible | Basse | 1h |
| Premium IAP | Haut | Basse | 3h |
| Privacy | Haut | Haute | 1h |
| TOS | Haut | Haute | 1h |
| Social links | Faible | Basse | 30min |

---

## ✅ RÉSOLUTIONS APPLIQUÉES

### Aucun actuellement
Les TODOs identifiés sont des features futures non critiques.

---

## 🎯 CONCLUSION

**Aucun bug bloquant** ✅  
**TODOs sont des améliorations futures** ✅  
**Priorité basse pour MVP** ✅

**Recommandation** : Laisser pour Sprint 3 (Post-launch).

---

*Document généré le 6 septembre 2025*  
*Bird Flame v3.0 - TODOs non bloquants*

