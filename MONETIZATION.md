# AdMob & IAP — production switch

## Ad units (Dart)

Test IDs are used by default. For production:

```bash
flutter build apk \
  --dart-define=ADMOB_USE_PROD=true \
  --dart-define=ADMOB_BANNER_ID=ca-app-pub-XXXX/YYYY \
  --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXXX/YYYY \
  --dart-define=ADMOB_REWARDED_ID=ca-app-pub-XXXX/YYYY
```

Also replace the **App ID** in:
- `android/app/src/main/AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`
- `ios/Runner/Info.plist` → `GADApplicationIdentifier`

## IAP Remove Ads

Product ID: `bird_flame_remove_ads` (non-consumable)

Create it in Play Console / App Store Connect with the same ID.
In debug, if the store product is missing, purchase unlocks premium locally for testing.
