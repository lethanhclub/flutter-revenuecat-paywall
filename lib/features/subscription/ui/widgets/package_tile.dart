import 'package:flutter/material.dart';

import '../../models/subscription_package.dart';

class PackageTile extends StatelessWidget {
  const PackageTile({
    super.key,
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final SubscriptionPackage package;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? colors.primary : colors.outline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_periodLabel(package), style: textTheme.titleMedium),
                        if (package.period == BillingPeriod.annual) ...[
                          const SizedBox(width: 8),
                          const _BestValueChip(),
                        ],
                      ],
                    ),
                    if (package.description.isNotEmpty)
                      Text(package.description, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Text(package.priceLabel, style: textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }

  static String _periodLabel(SubscriptionPackage package) => switch (package.period) {
    BillingPeriod.weekly => 'Weekly',
    BillingPeriod.monthly => 'Monthly',
    BillingPeriod.annual => 'Annual',
    BillingPeriod.lifetime => 'Lifetime',
    BillingPeriod.other => package.title,
  };
}

class _BestValueChip extends StatelessWidget {
  const _BestValueChip();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Best value',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onPrimaryContainer),
      ),
    );
  }
}
