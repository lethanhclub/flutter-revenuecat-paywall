import 'package:equatable/equatable.dart';

enum BillingPeriod { weekly, monthly, annual, lifetime, other }

/// App-level model for a purchasable plan.
///
/// The UI and the cubit only know about this class, never about RevenueCat
/// types, so the purchase provider can be swapped or mocked.
class SubscriptionPackage extends Equatable {
  const SubscriptionPackage({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    required this.period,
  });

  final String id;
  final String title;
  final String description;

  /// Localized price from the store, e.g. "$49.99".
  final String priceLabel;
  final BillingPeriod period;

  @override
  List<Object?> get props => [id, title, description, priceLabel, period];
}
