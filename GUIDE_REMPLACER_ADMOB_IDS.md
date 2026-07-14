# 🔧 GUIDE : REMPLACER LES IDs AdMob DE TEST

**Fichier** : `lib/services/ad_manager.dart`  
**Lignes** : 10-15  
**Priorité** : 🔴 **CRITIQUE**

---

## ⚠️ IMPORTANT

**Les IDs actuels sont des IDs de TEST fournis par Google AdMob.**
**Ils ne génèrent AUCUN revenu et ne doivent PAS être utilisés en production.**

---

## 📋 ÉTAPES POUR REMPLACER

### 1. Obtenir vos IDs Production AdMob

1. Connectez-vous à [AdMob Console](https://apps.admob.com/)
2. Créez ou sélectionnez votre application
3. Allez dans **Apps** > Votre app
4. Cliquez sur **Ad units**
5. Créez ou récupérez vos ad units :
   - **Banner Ad Unit**
   - **Interstitial Ad Unit**
   - **Rewarded Ad Unit**

### 2. Récupérer les IDs

Pour chaque ad unit, copiez l'**Ad unit ID** qui ressemble à :
```
ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX
```

### 3. Remplacer dans le Code

**Fichier** : `lib/services/ad_manager.dart`

```dart
// ❌ AVANT (IDs de TEST)
static const String _bannerAdUnitId =
    'ca-app-pub-3940256099942544/6300978111'; // ID DE TEST
static const String _interstitialAdUnitId =
    'ca-app-pub-3940256099942544/1033173712'; // ID DE TEST
static const String _rewardedAdUnitId =
    'ca-app-pub-3940256099942544/5224354917'; // ID DE TEST

// ✅ APRÈS (Vos IDs PRODUCTION)
static const String _bannerAdUnitId =
    'ca-app-pub-VOTRE-ID/XXXXXX'; // ID PRODUCTION
static const String _interstitialAdUnitId =
    'ca-app-pub-VOTRE-ID/XXXXXX'; // ID PRODUCTION
static const String _rewardedAdUnitId =
    'ca-app-pub-VOTRE-ID/XXXXXX'; // ID PRODUCTION
```

### 4. Vérifier

- ✅ Retirer les commentaires "ID DE TEST"
- ✅ Vérifier que les IDs commencent par `ca-app-pub-`
- ✅ Vérifier que ce sont vos IDs depuis AdMob Console
- ✅ Tester en mode production (pas en debug)

---

## 🔒 SÉCURITÉ

⚠️ **NE COMMITEZ PAS vos IDs AdMob dans un repo public !**

Si votre repo est public :
1. Utilisez des variables d'environnement
2. Ou créez un fichier `secrets.dart` (ajouté au `.gitignore`)

Exemple avec variables d'environnement :
```dart
static const String _bannerAdUnitId =
    String.fromEnvironment('ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111');
```

---

## ✅ CHECKLIST

- [ ] IDs AdMob obtenus depuis Console
- [ ] IDs remplacés dans `ad_manager.dart`
- [ ] Commentaires "TEST" retirés
- [ ] IDs vérifiés (format correct)
- [ ] Test en mode production
- [ ] Publicités s'affichent correctement

---

## 📝 NOTES

- Les IDs de test fonctionnent uniquement avec des **comptes de test AdMob**
- En production, utilisez **toujours** vos IDs réels
- Les IDs production commencent par `ca-app-pub-` suivi de votre Publisher ID
- Un ID de test ne génère **jamais** de revenu

---

*Guide créé le 6 septembre 2025*  
*Bird Flame v3.0 - Remplacement IDs AdMob*



