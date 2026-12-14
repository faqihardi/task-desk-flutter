import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../../models/ticket_model.dart';

class TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback? onTap;
  const TicketCard({super.key, required this.ticket, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final b = t.brightness;
    final status = ticket.status;
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _StatusBadge(status: status, brightness: b),
                  const Spacer(),
                  _PriorityBadge(priority: ticket.priority),
                ],
              ),
              const SizedBox(height: 8),
              Text(ticket.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(ticket.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(ticket.ticketCode,
                      style: t.textTheme.labelSmall?.copyWith(
                          color: t.colorScheme.primary,
                          fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(_formatDate(ticket.createdAt),
                      style: t.textTheme.labelSmall?.copyWith(
                          color: t.colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'Hari ini ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Brightness brightness;
  const _StatusBadge({required this.status, required this.brightness});

  IconData _icon() => switch (status) {
    AppConstants.sOpen => Icons.fiber_new,
    AppConstants.sInProgress => Icons.pending,
    AppConstants.sWaitingInfo => Icons.help_outline,
    AppConstants.sResolved => Icons.check_circle_outline,
    AppConstants.sClosed => Icons.cancel_outlined,
    _ => Icons.circle,
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.statusContainer(status, brightness),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_icon(), size: 14, color: AppColors.statusOn(status, brightness)),
        const SizedBox(width: 4),
        Text(AppConstants.statusLabels[status] ?? status,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.statusOn(status, brightness))),
      ],
    ),
  );
}

class _PriorityBadge extends StatelessWidget {
  final String priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.priority(priority).withAlpha(30),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
              color: AppColors.priority(priority), shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(AppConstants.priorityLabels[priority] ?? priority,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.priority(priority),
                fontWeight: FontWeight.w600)),
      ],
    ),
  );
}