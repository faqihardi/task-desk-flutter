import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/admin_update_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/widgets/ticket_badges.dart';
import '../models/ticket_model.dart';

class AdminUpdateView extends GetView<AdminUpdateController> {
  const AdminUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(controller.ticket.value?.ticketCode ?? 'Proses Tiket'),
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
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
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
        return RefreshIndicator(
          onRefresh: controller.refreshDetail,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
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
            Text(ticket.description, style: textTheme.bodyLarge),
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
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: ticket.attachmentUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(
                    height: 160,
                    color: colorScheme.surfaceContainerHighest,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (_, _, _) => Container(
                    height: 160,
                    color: colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: Icon(Icons.broken_image_outlined, size: 36),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onViewHistory,
                icon: const Icon(Icons.history),
                label: const Text('Lihat Riwayat'),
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
            Text(
              'Tiket belum diambil',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Ambil tiket ini untuk mulai memproses dan mengubah statusnya.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Obx(
              () => FilledButton.icon(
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
    return Container(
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
    );
  }
}

class _UpdateStatusForm extends StatelessWidget {
  final AdminUpdateController controller;

  const _UpdateStatusForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final selected = controller.selectedStatus.value;
          final isResolved = selected == AppConstants.sResolved;
          final busy = controller.isUploading.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ubah Status', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.availableStatuses.map((s) {
                  final label = AppConstants.statusLabels[s] ?? s;
                  return ChoiceChip(
                    label: Text(label),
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
                decoration: InputDecoration(
                  labelText: isResolved ? 'Catatan Solusi' : 'Catatan',
                  hintText: isResolved
                      ? 'Tuliskan solusi yang diberikan...'
                      : 'Tuliskan catatan tindak lanjut...',
                ),
              ),
              const SizedBox(height: 14),
              Text('Foto Bukti (Opsional)', style: textTheme.bodyMedium),
              const SizedBox(height: 8),
              if (controller.pickedImage.value != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        controller.pickedImage.value!,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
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
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => controller.pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Kamera'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => controller.pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galeri'),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: (selected == null || busy)
                    ? null
                    : controller.submitUpdate,
                child: Text(busy ? 'Menyimpan...' : 'Simpan Perubahan'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
