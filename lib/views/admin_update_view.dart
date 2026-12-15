import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/admin_update_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/widgets/attachment_preview.dart';
import '../core/widgets/state_views.dart';
import '../core/widgets/ticket_badges.dart';
import '../models/ticket_model.dart';

class AdminUpdateView extends GetView<AdminUpdateController> {
  const AdminUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(controller.ticket.value?.ticketCode ?? 'Proses Tiket'),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppStateView.loading(
            message: 'Memuat data tiket...',
          );
        }

        if (controller.error.value.isNotEmpty ||
            controller.ticket.value == null) {
          return AppStateView.error(
            title: 'Tiket tidak dapat dimuat',
            message: controller.error.value.isNotEmpty
                ? controller.error.value
                : 'Tiket tidak ditemukan.',
            onRetry: controller.refreshDetail,
            onRefresh: controller.refreshDetail,
          );
        }

        final ticket = controller.ticket.value!;
        return RefreshIndicator(
          onRefresh: controller.refreshDetail,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              _SummaryCard(
                ticket: ticket,
                brightness: brightness,
                onViewHistory: controller.openDetail,
              ),
              const SizedBox(height: 16),
              if (controller.canAssign)
                _AssignCard(controller: controller)
              else if (controller.isReadOnly)
                _ClosedBanner(rating: ticket.rating)
              else if (controller.canUpdate)
                _UpdateStatusForm(controller: controller),
            ],
          ),
        );
      }),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final TicketModel ticket;
  final Brightness brightness;
  final VoidCallback onViewHistory;

  const _SummaryCard({
    required this.ticket,
    required this.brightness,
    required this.onViewHistory,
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
            Text(
              ticket.description.isEmpty
                  ? 'Tanpa deskripsi'
                  : ticket.description,
              style: textTheme.bodyLarge,
            ),
            const Divider(height: 24),
            Text(
              'Pemohon: ${ticket.requesterName ?? '-'}',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Kategori: ${ticket.categoryName ?? '-'}',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Penanggung Jawab: ${ticket.assigneeName ?? 'Belum diambil'}',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            if (ticket.attachmentUrl != null &&
                ticket.attachmentUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              AttachmentPreview(
                url: ticket.attachmentUrl!,
                semanticLabel: 'Lampiran foto dari pemohon',
                height: 160,
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onViewHistory,
                icon: const Icon(Icons.history),
                label: const Text(
                  'Lihat Riwayat',
                  semanticsLabel: 'Lihat riwayat dan komentar tiket',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssignCard extends StatelessWidget {
  final AdminUpdateController controller;

  const _AssignCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Tiket belum diambil',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ambil tiket ini untuk mulai memproses dan mengubah statusnya.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: controller.isUploading.value
                      ? null
                      : controller.assignToMe,
                  icon: const Icon(Icons.assignment_ind_outlined),
                  label: Text(
                    controller.isUploading.value
                        ? 'Memproses...'
                        : 'Ambil Tiket',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClosedBanner extends StatelessWidget {
  final int? rating;

  const _ClosedBanner({this.rating});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semanticSummary = rating != null
        ? 'Tiket sudah ditutup oleh pemohon dengan rating $rating dari 5 bintang'
        : 'Tiket sudah ditutup oleh pemohon';

    return Semantics(
      label: semanticSummary,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tiket sudah ditutup oleh pemohon',
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            if (rating != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Rating: ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < rating! ? Icons.star : Icons.star_border,
                      size: 18,
                      color: i < rating!
                          ? Colors.amber
                          : colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UpdateStatusForm extends StatelessWidget {
  final AdminUpdateController controller;

  const _UpdateStatusForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final selected = controller.selectedStatus.value;
          final isResolved = selected == AppConstants.sResolved;
          final isWaiting = selected == AppConstants.sWaitingInfo;
          final busy = controller.isBusy;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('Ubah Status', style: textTheme.titleMedium),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.availableStatuses.map((s) {
                  final label = AppConstants.statusLabels[s] ?? s;
                  return ChoiceChip(
                    tooltip: 'Status $label',
                    label: Text(label, semanticsLabel: 'Status $label'),
                    selected: selected == s,
                    onSelected: busy ? null : (_) => controller.selectStatus(s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller.noteController,
                enabled: !busy,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: isResolved
                      ? 'Catatan Solusi (wajib)'
                      : isWaiting
                          ? 'Pertanyaan / Info yang Dibutuhkan (wajib)'
                          : 'Catatan (opsional)',
                  hintText: isResolved
                      ? 'Tuliskan solusi yang diberikan...'
                      : isWaiting
                          ? 'Jelaskan informasi tambahan yang diperlukan...'
                          : 'Tuliskan catatan tindak lanjut...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text('Foto Bukti (Opsional)',
                    style: textTheme.bodyMedium),
              ),
              const SizedBox(height: 8),
              if (controller.isCompressing.value)
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    label: 'Mengompres foto bukti',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text('Mengompres foto...',
                            style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                )
              else if (controller.pickedImage.value != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            controller.pickedImage.value!,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: 'Pratinjau foto bukti penyelesaian',
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            tooltip: 'Hapus foto',
                            onPressed: busy ? null : controller.removeImage,
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ],
                    ),
                    if (controller.pickedImageInfo.value.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.compress,
                              size: 14, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(
                            'Dikompres: ${controller.pickedImageInfo.value}',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: busy
                            ? null
                            : () => controller.pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text(
                          'Kamera',
                          semanticsLabel: 'Ambil foto bukti dengan kamera',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: busy
                            ? null
                            : () => controller.pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text(
                          'Galeri',
                          semanticsLabel: 'Pilih foto bukti dari galeri',
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                onPressed: (selected == null || busy)
                    ? null
                    : controller.submitUpdate,
                child: Text(
                  controller.isUploading.value
                      ? 'Menyimpan...'
                      : 'Simpan Perubahan',
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
