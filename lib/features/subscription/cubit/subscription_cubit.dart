import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/purchases_repository.dart';
import '../models/purchase_exception.dart';
import '../models/subscription_package.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._repository) : super(const SubscriptionState());

  final PurchasesRepository _repository;

  /// Loads the available plans and the current premium status.
  Future<void> load() async {
    emit(state.copyWith(status: SubscriptionStatus.loading, clearMessage: true));
    try {
      final packages = await _repository.getPackages();
      final isPremium = await _repository.isPremium();
      emit(
        state.copyWith(
          status: SubscriptionStatus.ready,
          packages: packages,
          isPremium: isPremium,
          selectedPackageId: _defaultSelection(packages),
        ),
      );
    } on PurchaseException catch (e) {
      emit(
        state.copyWith(status: SubscriptionStatus.failure, message: UserMessage.error(e.message)),
      );
    }
  }

  void selectPackage(String packageId) {
    if (state.isBusy) return;
    emit(state.copyWith(selectedPackageId: packageId, clearMessage: true));
  }

  Future<void> purchaseSelected() async {
    final packageId = state.selectedPackageId;
    if (packageId == null || state.isBusy) return;

    emit(state.copyWith(status: SubscriptionStatus.purchasing, clearMessage: true));
    try {
      final isPremium = await _repository.purchase(packageId);
      emit(
        state.copyWith(
          status: SubscriptionStatus.ready,
          isPremium: isPremium,
          message: isPremium
              ? const UserMessage.info('Welcome to Premium!')
              : const UserMessage.error(
                  'Payment went through but Premium is not active yet. Try Restore.',
                ),
        ),
      );
    } on PurchaseCancelled {
      // Closing the store sheet is a normal choice, so no message is shown.
      emit(state.copyWith(status: SubscriptionStatus.ready));
    } on PurchaseException catch (e) {
      emit(state.copyWith(status: SubscriptionStatus.ready, message: UserMessage.error(e.message)));
    }
  }

  Future<void> restore() async {
    if (state.isBusy) return;

    emit(state.copyWith(status: SubscriptionStatus.restoring, clearMessage: true));
    try {
      final isPremium = await _repository.restore();
      emit(
        state.copyWith(
          status: SubscriptionStatus.ready,
          isPremium: isPremium,
          message: isPremium
              ? const UserMessage.info('Your purchases have been restored.')
              : const UserMessage.info('No active subscription found.'),
        ),
      );
    } on PurchaseException catch (e) {
      emit(state.copyWith(status: SubscriptionStatus.ready, message: UserMessage.error(e.message)));
    }
  }

  /// Pre-selects the annual plan when available, as most paywalls do.
  static String? _defaultSelection(List<SubscriptionPackage> packages) {
    if (packages.isEmpty) return null;
    final annual = packages.where((p) => p.period == BillingPeriod.annual);
    return (annual.isNotEmpty ? annual.first : packages.first).id;
  }
}
