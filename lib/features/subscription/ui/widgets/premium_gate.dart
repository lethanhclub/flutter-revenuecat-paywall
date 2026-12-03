import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/subscription_cubit.dart';
import '../../cubit/subscription_state.dart';

/// Shows [child] only to premium users; everyone else sees a locked card.
class PremiumGate extends StatelessWidget {
  const PremiumGate({
    super.key,
    required this.featureName,
    required this.onUpgrade,
    required this.child,
  });

  final String featureName;
  final VoidCallback onUpgrade;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SubscriptionCubit, SubscriptionState, bool>(
      selector: (state) => state.isPremium,
      builder: (context, isPremium) {
        if (isPremium) return child;
        return Card(
          child: ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(featureName),
            subtitle: const Text('Available with Premium'),
            trailing: FilledButton.tonal(onPressed: onUpgrade, child: const Text('Unlock')),
          ),
        );
      },
    );
  }
}
