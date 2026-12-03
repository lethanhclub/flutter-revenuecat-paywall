import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../models/purchase_exception.dart';
import '../models/subscription_package.dart';
import 'purchases_repository.dart';

/// [PurchasesRepository] backed by the RevenueCat SDK.
class RevenueCatPurchasesRepository implements PurchasesRepository {
  RevenueCatPurchasesRepository({required this.entitlementId});

  /// Entitlement identifier configured in the RevenueCat dashboard.
  final String entitlementId;

  /// RevenueCat packages from the last [getPackages] call, keyed by id.
  final Map<String, Package> _packagesById = {};

  /// Must be called once before the repository is used.
  static Future<void> configure(String apiKey) async {
    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);
    await Purchases.configure(PurchasesConfiguration(apiKey));
  }

  @override
  Future<List<SubscriptionPackage>> getPackages() => _guard(() async {
    final offerings = await Purchases.getOfferings();
    final packages = offerings.current?.availablePackages ?? const <Package>[];
    _packagesById
      ..clear()
      ..addEntries(packages.map((p) => MapEntry(p.identifier, p)));
    return packages.map(_toModel).toList();
  });

  @override
  Future<bool> purchase(String packageId) => _guard(() async {
    final package = _packagesById[packageId];
    if (package == null) {
      throw const PurchaseFailed('This plan is no longer available. Please reload.');
    }
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return _hasEntitlement(result.customerInfo);
  });

  @override
  Future<bool> restore() => _guard(() async {
    final customerInfo = await Purchases.restorePurchases();
    return _hasEntitlement(customerInfo);
  });

  @override
  Future<bool> isPremium() => _guard(() async {
    final customerInfo = await Purchases.getCustomerInfo();
    return _hasEntitlement(customerInfo);
  });

  bool _hasEntitlement(CustomerInfo customerInfo) =>
      customerInfo.entitlements.active.containsKey(entitlementId);

  /// Maps SDK errors (thrown as [PlatformException]) to [PurchaseException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      throw switch (code) {
        PurchasesErrorCode.purchaseCancelledError => const PurchaseCancelled(),
        PurchasesErrorCode.networkError => const PurchaseNetworkError(),
        _ => PurchaseFailed(e.message ?? 'Something went wrong. Please try again.'),
      };
    }
  }

  static SubscriptionPackage _toModel(Package package) => SubscriptionPackage(
    id: package.identifier,
    title: package.storeProduct.title,
    description: package.storeProduct.description,
    priceLabel: package.storeProduct.priceString,
    period: switch (package.packageType) {
      PackageType.weekly => BillingPeriod.weekly,
      PackageType.monthly => BillingPeriod.monthly,
      PackageType.annual => BillingPeriod.annual,
      PackageType.lifetime => BillingPeriod.lifetime,
      _ => BillingPeriod.other,
    },
  );
}
