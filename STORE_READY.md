# Store-ready checklist — Bird Flame

## Build
- [ ] `flutter build appbundle` / `flutter build ipa` en **release**
- [ ] AdMob App ID prod dans `AndroidManifest.xml` + `Info.plist`
- [ ] Ad units via `--dart-define=ADMOB_USE_PROD=true` + IDs (voir `MONETIZATION.md`)
- [ ] Produit IAP `bird_flame_remove_ads` créé (Play / App Store)

## Contenu store
- [ ] Icône 512 / 1024
- [ ] Screenshots téléphone (et tablette si ciblé)
- [ ] Textes : voir `STORE_LISTINGS.md` (mettre à jour vent / Perfect / Premium)
- [ ] Privacy policy URL live (`PRIVACY_POLICY.md`)

## QA rapide
- [ ] Premier lancement : welcome + tutoriel play
- [ ] Tap to start → pipes / vent / score
- [ ] Game over → pièces → revive (pub / coins / premium)
- [ ] Boutique : achat power-up, restore IAP
- [ ] Paramètres : réduire animations
- [ ] Premium : plus de bannières / interstitiels

## Version
Bump `pubspec.yaml` version avant soumission.
