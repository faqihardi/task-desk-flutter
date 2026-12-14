import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/detail_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../core/widgets/ticket_badges.dart';
import '../models/ticket_log_model.dart';
import '../models/ticket_model.dart';

class TicketDetailView extends GetView<TicketDetailController> {
  const TicketDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(controller.ticket.value?.ticketCode ?? 'Detail Tiket'),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty ||
            controller.ticket.value == null) {
          return RefreshIndicator(
            onRefresh: controller.refreshDetail,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.error.value.isNotEmpty
                                ? controller.error.value
                                : 'Tiket tidak ditemukan.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: controller.refreshDetail,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final ticket = controller.ticket.value!;
        final logs = controller.logs;

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refreshDetail,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    _HeaderSection(
                      ticket: ticket,
                      brightness: brightness,
                    ),
                    if (ticket.attachmentUrl != null &&
                        ticket.attachmentUrl!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _AttachmentPreview(
                        url: ticket.attachmentUrl!,
                        semanticLabel: 'Lampiran foto tiket',
                      ),
                    ],
                    if (controller.canClose) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        label: 'Tutup tiket dan beri rating',
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: controller.isClosing.value
                                ? null
                                : controller.openCloseDialog,
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(
                              controller.isClosing.value
                                  ? 'Menutup Tiket...'
                                  : 'Tutup Tiket',
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (ticket.status == AppConstants.sClosed &&
                        ticket.rating != null) ...[
                      const SizedBox(height: 16),
                      _RatingSummary(rating: ticket.rating!),
                    ],
                    const SizedBox(height: 24),
                    Text('Aktivitas & Timeline', style: textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (logs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Belum ada aktivitas',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...logs.map((log) => _TimelineItem(log: log)),
                  ],
                ),
              ),
            ),
            if (controller.canComment) _CommentComposer(controller: controller),
          ],
        );
      }),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final TicketModel ticket;
  final Brightness brightness;

  const _HeaderSection({
    required this.ticket,
    required this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusBadge(status: ticket.status, brightness: brightness),
                PriorityBadge(priority: ticket.priority),
              ],
            ),
            const SizedBox(height: 12),
            Text(ticket.title, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(ticket.description, style: textTheme.bodyLarge),
            const Divider(height: 24),
            _MetaRow(
              label: 'Kategori',
              value: ticket.categoryName ?? '-',
            ),
            const SizedBox(height: 6),
            _MetaRow(
              label: 'Pemohon',
              value: ticket.requesterName ?? '-',
            ),
            const SizedBox(height: 6),
            _MetaRow(
              label: 'Penanggung Jawab',
              value: ticket.assigneeName ?? 'Belum ditugaskan',
            ),
            const SizedBox(height: 6),
            _MetaRow(
              label: 'Dibuat',
              value: DateFormatter.full(ticket.createdAt),
            ),
            const SizedBox(height: 6),
            _MetaRow(
              label: 'Diperbarui',
              value: DateFormatter.full(ticket.updatedAt),
              valueColor: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MetaRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 132,
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(color: valueColor),
          ),
        ),
      ],
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  final String url;
  final String semanticLabel;
  final double height;

  const _AttachmentPreview({
    required this.url,
    required this.semanticLabel,
    this.height = 180,
  });

  void _openFullScreen() {
    Get.dialog(
      Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Lampiran Foto'),
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.contain,
                placeholder: (_, _) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (_, _, _) => const Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: _openFullScreen,
        borderRadius: BorderRadius.circular(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: url,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              height: height,
              color: colorScheme.surfaceContainerHighest,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (_, _, _) => Container(
              height: height,
              color: colorScheme.surfaceContainerHighest,
              child: const Center(
                child: Icon(Icons.broken_image_outlined, size: 36),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  final int rating;

  const _RatingSummary({required this.rating});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            'Penilaian Anda:',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 8),
          ...List.generate(
            5,
            (i) => Icon(
              i < rating ? Icons.star : Icons.star_border,
              size: 18,
              color: i < rating ? Colors.amber : colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final TicketLogModel log;

  const _TimelineItem({required this.log});

  IconData _icon() => switch (log.actionType) {
        'STATUS_CHANGE' => Icons.sync_alt,
        'ASSIGNED' => Icons.person_add_alt_1,
        _ => Icons.chat_bubble_outline,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.secondaryContainer,
            child: Icon(
              _icon(),
              size: 16,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        log.actorName ?? 'Pengguna',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      DateFormatter.full(log.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (log.message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(log.message, style: textTheme.bodyMedium),
                ],
                if (log.attachmentUrl != null &&
                    log.attachmentUrl!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _AttachmentPreview(
                    url: log.attachmentUrl!,
                    semanticLabel: 'Lampiran foto aktivitas',
                    height: 120,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  final TicketDetailController controller;

  const _CommentComposer({required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: Obx(
          () => Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.commentController,
                  enabled: !controller.isSending.value,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Tulis komentar...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Kirim komentar',
                onPressed: controller.isSending.value
                    ? null
                    : controller.sendComment,
                icon: controller.isSending.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
