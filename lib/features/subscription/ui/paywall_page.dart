import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/subscription_cubit.dart';
import '../cubit/subscription_state.dart';
import 'widgets/package_tile.dart';

class PaywallPage extends StatelessWidget {
  const PaywallPage({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const PaywallPage());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Go Premium')),
      body: MultiBlocListener(
        listeners: [
          BlocListener<SubscriptionCubit, SubscriptionState>(
            listenWhen: (previous, current) =>
                current.message != null && previous.message != current.message,
            listener: (context, state) => _showMessage(context, state.message!),
          ),
          BlocListener<SubscriptionCubit, SubscriptionState>(
            listenWhen: (previous, current) => !previous.isPremium && current.isPremium,
            listener: (context, _) => Navigator.of(context).pop(),
          ),
        ],
        child: BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, state) => switch (state.status) {
            SubscriptionStatus.initial ||
            SubscriptionStatus.loading => const Center(child: CircularProgressIndicator()),
            SubscriptionStatus.failure => _LoadError(
              message: state.message?.text,
              onRetry: () => context.read<SubscriptionCubit>().load(),
            ),
            _ => _PaywallContent(state: state),
          },
        ),
      ),
    );
  }

  static void _showMessage(BuildContext context, UserMessage message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message.text),
          backgroundColor: message.isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }
}

class _PaywallContent extends StatelessWidget {
  const _PaywallContent({required this.state});

  final SubscriptionState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SubscriptionCubit>();
    final textTheme = Theme.of(context).textTheme;

    if (state.packages.isEmpty) {
      return const Center(child: Text('No plans available right now.'));
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Unlock everything', style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          const _Benefit('Advanced statistics'),
          const _Benefit('Unlimited history'),
          const _Benefit('No ads'),
          const SizedBox(height: 16),
          for (final package in state.packages)
            PackageTile(
              package: package,
              selected: package.id == state.selectedPackageId,
              onTap: state.isBusy ? null : () => cubit.selectPackage(package.id),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: state.isBusy ? null : cubit.purchaseSelected,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: state.status == SubscriptionStatus.purchasing
                ? const _ButtonSpinner()
                : const Text('Continue'),
          ),
          TextButton(
            onPressed: state.isBusy ? null : cubit.restore,
            child: state.status == SubscriptionStatus.restoring
                ? const _ButtonSpinner()
                : const Text('Restore purchases'),
          ),
          const SizedBox(height: 8),
          Text(
            'Subscriptions renew automatically until cancelled in your store account settings.',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message ?? 'Could not load plans.', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2));
  }
}
