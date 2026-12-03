import 'package:equatable/equatable.dart';

import '../models/subscription_package.dart';

enum SubscriptionStatus { initial, loading, ready, purchasing, restoring, failure }

/// A one-off message for the UI to show (e.g. in a SnackBar).
class UserMessage extends Equatable {
  const UserMessage.info(this.text) : isError = false;
  const UserMessage.error(this.text) : isError = true;

  final String text;
  final bool isError;

  @override
  List<Object?> get props => [text, isError];
}

class SubscriptionState extends Equatable {
  const SubscriptionState({
    this.status = SubscriptionStatus.initial,
    this.packages = const [],
    this.selectedPackageId,
    this.isPremium = false,
    this.message,
  });

  final SubscriptionStatus status;
  final List<SubscriptionPackage> packages;
  final String? selectedPackageId;
  final bool isPremium;
  final UserMessage? message;

  bool get isBusy =>
      status == SubscriptionStatus.purchasing || status == SubscriptionStatus.restoring;

  SubscriptionState copyWith({
    SubscriptionStatus? status,
    List<SubscriptionPackage>? packages,
    String? selectedPackageId,
    bool? isPremium,
    UserMessage? message,
    bool clearMessage = false,
  }) {
    return SubscriptionState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      selectedPackageId: selectedPackageId ?? this.selectedPackageId,
      isPremium: isPremium ?? this.isPremium,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, packages, selectedPackageId, isPremium, message];
}
