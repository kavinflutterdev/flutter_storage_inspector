import 'package:flutter/material.dart';

/// Summary card for one storage backend.
class StorageDashboardCard extends StatelessWidget {
  /// Creates a summary card for a storage backend.
  const StorageDashboardCard({
    required this.title,
    required this.metrics,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  /// Card title shown above the metric list.
  final String title;

  /// Summary strings rendered inside the card.
  final List<String> metrics;

  /// Whether the card is highlighted as selected.
  final bool isSelected;

  /// Callback invoked when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 240,
      decoration: BoxDecoration(
        color:
            isSelected
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: metrics.length,
                  itemBuilder: (context, index) {
                    return Text(
                      metrics[index],
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
