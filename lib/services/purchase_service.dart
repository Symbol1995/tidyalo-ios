import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/app_config.dart';
import 'ads_service.dart';

/// Outcome of a restore request, shown to the player.
enum RestoreResult { restored, none, unavailable }

/// StoreKit purchase of the non-consumable `tidyalo_remove_ads_pro`.
/// Owning it sets AdsService.isPro. Restore lives in Settings, as Apple requires.
class PurchaseService extends ChangeNotifier {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  InAppPurchase get _iap => InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;

  /// Localized App Store price, for example "2,99 €". Null until the product loads.
  String? price;
  bool available = false;
  bool pending = false;
  String? lastError;

  Completer<RestoreResult>? _restoreCompleter;
  bool _restoredSomething = false;

  Future<void> start() async {
    if (_sub != null) return;
    try {
      _sub = _iap.purchaseStream.listen(_onPurchases, onError: (Object e) => debugPrint('Tidyalo IAP stream error: $e'));
      available = await _iap.isAvailable();
      if (!available) {
        notifyListeners();
        return;
      }
      final response = await _iap.queryProductDetails({AppConfig.proProductId});
      if (response.productDetails.isNotEmpty) {
        _product = response.productDetails.first;
        price = _product!.price;
      } else {
        debugPrint(
          'Tidyalo IAP: product ${AppConfig.proProductId} not found (${response.notFoundIDs}) ${response.error?.message ?? ''}',
        );
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Tidyalo IAP start failed: $e');
    }
  }

  /// Opens the App Store purchase sheet. Returns false if the store or product is missing.
  Future<bool> buy() async {
    final product = _product;
    if (!available || product == null) return false;
    try {
      return await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
    } catch (e) {
      debugPrint('Tidyalo IAP buy failed: $e');
      return false;
    }
  }

  /// Asks StoreKit for previous transactions of this Apple ID.
  Future<RestoreResult> restore() async {
    if (!available) return RestoreResult.unavailable;
    _restoredSomething = false;
    final completer = _restoreCompleter = Completer<RestoreResult>();
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Tidyalo IAP restore failed: $e');
      _restoreCompleter = null;
      return RestoreResult.unavailable;
    }
    Future<void>.delayed(const Duration(seconds: 6), () {
      if (!completer.isCompleted) {
        completer.complete(_restoredSomething ? RestoreResult.restored : RestoreResult.none);
      }
    });
    return completer.future;
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final purchase in list) {
      if (purchase.productID != AppConfig.proProductId) {
        if (purchase.pendingCompletePurchase) await _iap.completePurchase(purchase);
        continue;
      }
      switch (purchase.status) {
        case PurchaseStatus.pending:
          pending = true;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          pending = false;
          AdsService.instance.updatePro(true);
          if (purchase.status == PurchaseStatus.restored) _restoredSomething = true;
        case PurchaseStatus.error:
          pending = false;
          lastError = purchase.error?.message;
        case PurchaseStatus.canceled:
          pending = false;
      }
      if (purchase.pendingCompletePurchase) await _iap.completePurchase(purchase);
    }
    final completer = _restoreCompleter;
    if (completer != null && !completer.isCompleted && _restoredSomething) {
      completer.complete(RestoreResult.restored);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
