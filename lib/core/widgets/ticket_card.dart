import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../utils/date_formatter.dart';
import '../../models/ticket_model.dart';
import 'ticket_badges.dart';

class TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback? onTap;
  final bool showUpdateDot;
  const TicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.showUpdateDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final b = t.brightness;
    final statusLabel =
        AppConstants.statusLabels[ticket.status] ?? ticket.status;
    final priorityLabel =
        AppConstants.priorityLabels[ticket.priority] ?? ticket.priority;
    final date = DateFormatter.relative(ticket.createdAt);

    return Semantics(
      button: onTap != null,
      label:
          'Tiket ${ticket.ticketCode}. ${ticket.title}. '
          'Status $statusLabel, prioritas $priorityLabel. Dibuat $date.',
      hint: onTap != null ? 'Ketuk dua kali untuk melihat detail' : null,
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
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
                    StatusBadge(status: ticket.status, brightness: b),
                    const Spacer(),
                    PriorityBadge(priority: ticket.priority),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ticket.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.titleMedium,
                      ),
                    ),
                    if (showUpdateDot) ...[
                      const SizedBox(width: 8),
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: t.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.description.isEmpty
                      ? 'Tanpa deskripsi'
                      : ticket.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ticket.requesterName != null &&
                                ticket.requesterName!.trim().isNotEmpty
                            ? '${ticket.ticketCode} · ${ticket.requesterName}'
                            : ticket.ticketCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.labelSmall?.copyWith(
                          color: t.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (ticket.attachmentUrl != null &&
                        ticket.attachmentUrl!.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.attach_file,
                        size: 14,
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ],
                    const SizedBox(width: 8),
                    Text(
                      date,
                      style: t.textTheme.labelSmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
