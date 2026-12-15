import 'package:flutter/material.dart';

import '../../models/ticket_model.dart';
import '../constants/app_constants.dart';
import '../utils/date_formatter.dart';
import 'ticket_badges.dart';

class AdminTicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback? onTap;
  final bool showUpdateDot;

  const AdminTicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.showUpdateDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final requester = ticket.requesterName ?? 'Pemohon';
    final category = ticket.categoryName ?? '-';
    final assignee = ticket.assigneeName != null
        ? 'Ditangani: ${ticket.assigneeName}'
        : 'Belum diambil';

    final statusLabel =
        AppConstants.statusLabels[ticket.status] ?? ticket.status;
    final priorityLabel =
        AppConstants.priorityLabels[ticket.priority] ?? ticket.priority;

    return Semantics(
      button: onTap != null,
      onTap: onTap,
      label: 'Tiket ${ticket.ticketCode}, ${ticket.title}. '
          'Status $statusLabel, prioritas $priorityLabel. '
          'Pemohon $requester, kategori $category. $assignee.',
      hint: onTap != null ? 'Ketuk dua kali untuk memproses tiket' : null,
      excludeSemantics: true,
      child: Card(
        elevation: 2,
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
                    Text(
                      ticket.ticketCode,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    PriorityBadge(priority: ticket.priority),
                    const SizedBox(width: 6),
                    StatusBadge(
                      status: ticket.status,
                      brightness: brightness,
                    ),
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
                        style: textTheme.titleMedium,
                      ),
                    ),
                    if (showUpdateDot) ...[
                      const SizedBox(width: 8),
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$requester · $category',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormatter.relative(ticket.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  assignee,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: ticket.assigneeName != null
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
