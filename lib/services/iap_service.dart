import 'dart:async';

import 'package:bird_flame/config/economy.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/services/premium_service.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Non-consumable "Remove Ads" / Premium purchase.
class IapService {
  static final InAppPurchase _iap = InAppPurchase.instance;
  static StreamSubscription<List<PurchaseDetails>>? _subscription;
  static bool _available = false;
  static ProductDetails? _removeAdsProduct;

  static bool get isAvailable => _available;
  static ProductDetails? get removeAdsProduct => _removeAdsProduct;
  static String get displayPrice =>
      _removeAdsProduct?.price ?? Economy.premiumDisplayPrice;

  static Future<void> initialize({required PlayerData playerData}) async {
    _available = await _iap.isAvailable();
    if (!_available) {
      if (kDebugMode) {
        print('IAP: store not available');
      }
      return;
    }

    _subscription ??= _iap.purchaseStream.listen(
      (purchases) => _onPurchases(purchases, playerData),
      onError: (e) {
        if (kDebugMode) print('IAP stream error: $e');
      },
    );

    await _queryProducts();
    await _iap.restorePurchases();
  }

  static Future<void> _queryProducts() async {
    final response = await _iap.queryProductDetails({
      Economy.removeAdsProductId,
    });
    if (response.productDetails.isNotEmpty) {
      _removeAdsProduct = response.productDetails.first;
    }
    if (kDebugMode && response.notFoundIDs.isNotEmpty) {
      print('IAP products not found: ${response.notFoundIDs}');
    }
  }

  static Future<bool> buyRemoveAds(PlayerData playerData) async {
    if (PremiumService.isPremium) return true;

    // Debug fallback when store product is missing (local/dev only)
    if (kDebugMode && (_removeAdsProduct == null || !_available)) {
      await PremiumService.activate(playerData);
      return true;
    }

    if (!_available || _removeAdsProduct == null) {
      return false;
    }

    final param = PurchaseParam(productDetails: _removeAdsProduct!);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  static Future<void> restore(PlayerData playerData) async {
    if (!_available) return;
    await _iap.restorePurchases();
  }

  static Future<void> _onPurchases(
    List<PurchaseDetails> purchases,
    PlayerData playerData,
  ) async {
    for (final purchase in purchases) {
      if (purchase.productID != Economy.removeAdsProductId) continue;

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await PremiumService.activate(playerData);
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  static Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
