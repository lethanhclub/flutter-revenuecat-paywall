import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:revenuecat_paywall/features/subscription/cubit/subscription_cubit.dart';
import 'package:revenuecat_paywall/features/subscription/cubit/subscription_state.dart';
import 'package:revenuecat_paywall/features/subscription/data/purchases_repository.dart';
import 'package:revenuecat_paywall/features/subscription/models/purchase_exception.dart';
import 'package:revenuecat_paywall/features/subscription/models/subscription_package.dart';

class _MockPurchasesRepository extends Mock implements PurchasesRepository {}

const _monthly = SubscriptionPackage(
  id: 'monthly',
  title: 'Monthly',
  description: '',
  priceLabel: r'$7.99',
  period: BillingPeriod.monthly,
);
const _annual = SubscriptionPackage(
  id: 'annual',
  title: 'Annual',
  description: '',
  priceLabel: r'$49.99',
  period: BillingPeriod.annual,
);

const _ready = SubscriptionState(
  status: SubscriptionStatus.ready,
  packages: [_monthly, _annual],
  selectedPackageId: 'annual',
);

void main() {
  late _MockPurchasesRepository repository;

  setUp(() => repository = _MockPurchasesRepository());

  group('load', () {
    blocTest<SubscriptionCubit, SubscriptionState>(
      'emits ready with packages and pre-selects the annual plan',
      setUp: () {
        when(() => repository.getPackages()).thenAnswer((_) async => [_monthly, _annual]);
        when(() => repository.isPremium()).thenAnswer((_) async => false);
      },
      build: () => SubscriptionCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => const [SubscriptionState(status: SubscriptionStatus.loading), _ready],
    );

    blocTest<SubscriptionCubit, SubscriptionState>(
      'emits failure with a message when offerings cannot be loaded',
      setUp: () => when(() => repository.getPackages()).thenThrow(const PurchaseNetworkError()),
      build: () => SubscriptionCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        const SubscriptionState(status: SubscriptionStatus.loading),
        SubscriptionState(
          status: SubscriptionStatus.failure,
          message: UserMessage.error(const PurchaseNetworkError().message),
        ),
      ],
    );
  });

  group('purchaseSelected', () {
    blocTest<SubscriptionCubit, SubscriptionState>(
      'unlocks premium after a successful purchase',
      setUp: () => when(() => repository.purchase('annual')).thenAnswer((_) async => true),
      build: () => SubscriptionCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.purchaseSelected(),
      expect: () => [
        _ready.copyWith(status: SubscriptionStatus.purchasing),
        _ready.copyWith(isPremium: true, message: const UserMessage.info('Welcome to Premium!')),
      ],
    );

    blocTest<SubscriptionCubit, SubscriptionState>(
      'returns to ready without a message when the user cancels',
      setUp: () => when(() => repository.purchase('annual')).thenThrow(const PurchaseCancelled()),
      build: () => SubscriptionCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.purchaseSelected(),
      expect: () => [_ready.copyWith(status: SubscriptionStatus.purchasing), _ready],
    );

    blocTest<SubscriptionCubit, SubscriptionState>(
      'shows an error message when the purchase fails',
      setUp: () => when(() => repository.purchase('annual')).thenThrow(const PurchaseFailed()),
      build: () => SubscriptionCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.purchaseSelected(),
      expect: () => [
        _ready.copyWith(status: SubscriptionStatus.purchasing),
        _ready.copyWith(message: UserMessage.error(const PurchaseFailed().message)),
      ],
    );

    blocTest<SubscriptionCubit, SubscriptionState>(
      'does nothing when no plan is selected',
      build: () => SubscriptionCubit(repository),
      seed: () => const SubscriptionState(status: SubscriptionStatus.ready),
      act: (cubit) => cubit.purchaseSelected(),
      expect: () => const <SubscriptionState>[],
      verify: (_) => verifyNever(() => repository.purchase(any())),
    );
  });

  group('restore', () {
    blocTest<SubscriptionCubit, SubscriptionState>(
      'unlocks premium when an active subscription is restored',
      setUp: () => when(() => repository.restore()).thenAnswer((_) async => true),
      build: () => SubscriptionCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.restore(),
      expect: () => [
        _ready.copyWith(status: SubscriptionStatus.restoring),
        _ready.copyWith(
          isPremium: true,
          message: const UserMessage.info('Your purchases have been restored.'),
        ),
      ],
    );

    blocTest<SubscriptionCubit, SubscriptionState>(
      'tells the user when there is nothing to restore',
      setUp: () => when(() => repository.restore()).thenAnswer((_) async => false),
      build: () => SubscriptionCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.restore(),
      expect: () => [
        _ready.copyWith(status: SubscriptionStatus.restoring),
        _ready.copyWith(message: const UserMessage.info('No active subscription found.')),
      ],
    );
  });
}
