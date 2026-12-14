import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final Brightness brightness;

  const StatusBadge({
    super.key,
    required this.status,
    required this.brightness,
  });

  IconData _icon() => switch (status) {
        AppConstants.sOpen => Icons.fiber_new,
        AppConstants.sInProgress => Icons.pending,
        AppConstants.sWaitingInfo => Icons.help_outline,
        AppConstants.sResolved => Icons.check_circle_outline,
        AppConstants.sClosed => Icons.cancel_outlined,
        _ => Icons.circle,
      };

  @override
  Widget build(BuildContext context) {
    final label = AppConstants.statusLabels[status] ?? status;
    final onColor = AppColors.statusOn(status, brightness);
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.statusContainer(status, brightness),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon(), size: 14, color: onColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: onColor),
            ),
          ],
        ),
      ),
    );
  }
}

class PriorityBadge extends StatelessWidget {
  final String priority;

  const PriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final label = AppConstants.priorityLabels[priority] ?? priority;
    final color = AppColors.priority(priority);
    return Semantics(
      label: 'Prioritas: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
