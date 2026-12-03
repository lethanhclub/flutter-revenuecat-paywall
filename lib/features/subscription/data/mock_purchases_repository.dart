import '../models/purchase_exception.dart';
import '../models/subscription_package.dart';
import 'purchases_repository.dart';

/// In-memory repository used when no RevenueCat API key is provided.
///
/// Each plan triggers a different path so every UI state can be tried
/// without a store account:
/// - Annual: purchase succeeds.
/// - Monthly: fails with a network error.
/// - Weekly: behaves as if the user cancelled.
class MockPurchasesRepository implements PurchasesRepository {
  MockPurchasesRepository({this.latency = const Duration(milliseconds: 700)});

  final Duration latency;
  bool _isPremium = false;

  static const packages = [
    SubscriptionPackage(
      id: r'$rc_weekly',
      title: 'Weekly',
      description: 'Try everything for a week.',
      priceLabel: r'$2.99',
      period: BillingPeriod.weekly,
    ),
    SubscriptionPackage(
      id: r'$rc_monthly',
      title: 'Monthly',
      description: 'Flexible, cancel anytime.',
      priceLabel: r'$7.99',
      period: BillingPeriod.monthly,
    ),
    SubscriptionPackage(
      id: r'$rc_annual',
      title: 'Annual',
      description: 'Best value: 12 months for the price of 6.',
      priceLabel: r'$49.99',
      period: BillingPeriod.annual,
    ),
  ];

  @override
  Future<List<SubscriptionPackage>> getPackages() async {
    await Future<void>.delayed(latency);
    return packages;
  }

  @override
  Future<bool> purchase(String packageId) async {
    await Future<void>.delayed(latency);
    final package = packages.where((p) => p.id == packageId).firstOrNull;
    switch (package?.period) {
      case null:
        throw const PurchaseFailed('This plan is no longer available.');
      case BillingPeriod.weekly:
        throw const PurchaseCancelled();
      case BillingPeriod.monthly:
        throw const PurchaseNetworkError();
      case BillingPeriod.annual:
      case BillingPeriod.lifetime:
      case BillingPeriod.other:
        _isPremium = true;
        return true;
    }
  }

  @override
  Future<bool> restore() async {
    await Future<void>.delayed(latency);
    return _isPremium;
  }

  @override
  Future<bool> isPremium() async => _isPremium;
}
