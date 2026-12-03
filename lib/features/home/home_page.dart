import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../subscription/cubit/subscription_cubit.dart';
import '../subscription/cubit/subscription_state.dart';
import '../subscription/ui/paywall_page.dart';
import '../subscription/ui/widgets/premium_gate.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.isDemoMode});

  final bool isDemoMode;

  void _openPaywall(BuildContext context) => Navigator.of(context).push(PaywallPage.route());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paywall Sample'),
        actions: [
          BlocSelector<SubscriptionCubit, SubscriptionState, bool>(
            selector: (state) => state.isPremium,
            builder: (context, isPremium) => isPremium
                ? const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Chip(label: Text('Premium')),
                  )
                : TextButton(onPressed: () => _openPaywall(context), child: const Text('Upgrade')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isDemoMode) const _DemoModeBanner(),
          const Card(
            child: ListTile(
              leading: Icon(Icons.today_outlined),
              title: Text('Daily summary'),
              subtitle: Text('Free for everyone'),
            ),
          ),
          PremiumGate(
            featureName: 'Advanced statistics',
            onUpgrade: () => _openPaywall(context),
            child: const Card(
              child: ListTile(
                leading: Icon(Icons.insights_outlined),
                title: Text('Advanced statistics'),
                subtitle: Text('Unlocked. Thanks for supporting the app!'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoModeBanner extends StatelessWidget {
  const _DemoModeBanner();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'Demo mode: no RevenueCat key found. Annual succeeds, Monthly fails '
          'with a network error and Weekly simulates a cancel.',
          style: TextStyle(color: colors.onTertiaryContainer),
        ),
      ),
    );
  }
}
