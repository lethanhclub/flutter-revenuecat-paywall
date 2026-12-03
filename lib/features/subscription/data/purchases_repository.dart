import '../models/subscription_package.dart';

/// Contract for anything that can sell and verify the premium subscription.
///
/// Every method throws a `PurchaseException` on failure.
abstract interface class PurchasesRepository {
  /// Plans from the current offering, in display order.
  Future<List<SubscriptionPackage>> getPackages();

  /// Buys the package with [packageId] and returns whether premium is active.
  Future<bool> purchase(String packageId);

  /// Restores previous purchases and returns whether premium is active.
  Future<bool> restore();

  /// Whether the user currently has the premium entitlement.
  Future<bool> isPremium();
}
