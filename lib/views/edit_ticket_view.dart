import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/edit_ticket_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/state_views.dart';
import '../models/category_model.dart';

class EditTicketView extends GetView<EditTicketController> {
  const EditTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await controller.onWillPop();
        if (ok && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Edit Tiket', style: t.textTheme.titleLarge),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const AppStateView.loading(message: 'Memuat data tiket...');
          }
          if (controller.error.value.isNotEmpty) {
            return AppStateView.error(
              title: 'Tiket tidak dapat diedit',
              message: controller.error.value,
              onRetry: controller.load,
            );
          }
          return _EditForm(controller: controller);
        }),
      ),
    );
  }
}

class _EditForm extends StatelessWidget {
  final EditTicketController controller;
  const _EditForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Form(
      key: controller.formKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(() => DropdownButtonFormField<CategoryModel>(
                  initialValue: controller.selectedCategory.value,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: controller.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                      .toList(),
                  onChanged: controller.isBusy ? null : controller.selectCategory,
                )),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text('Prioritas', style: t.textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Obx(() => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.priorities.map((p) {
                    final selected = controller.selectedPriority.value == p;
                    final label = AppConstants.priorityLabels[p] ?? p;
                    return ChoiceChip(
                      tooltip: 'Prioritas $label',
                      label: Text(label, semanticsLabel: 'Prioritas $label'),
                      selected: selected,
                      selectedColor: AppColors.priority(p),
                      labelStyle: t.textTheme.labelSmall?.copyWith(
                        color: selected ? Colors.white : AppColors.priority(p),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: controller.isBusy
                          ? null
                          : (_) => controller.selectPriority(p),
                    );
                  }).toList(),
                )),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.titleCtrl,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 120,
              validator: controller.validateTitle,
              decoration: const InputDecoration(
                labelText: 'Judul',
                hintText: 'Contoh: Printer lab 3 tidak bisa mencetak',
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.descCtrl,
              minLines: 4,
              maxLines: 8,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              validator: controller.validateDescription,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText:
                    'Jelaskan kendala, lokasi, dan langkah yang sudah dicoba',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child:
                  Text('Lampiran Foto (opsional)', style: t.textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (controller.isCompressing.value) {
                return Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: t.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 12),
                      Text('Mengompres foto...', style: t.textTheme.bodyMedium),
                    ],
                  ),
                );
              }

              final newPhoto = controller.photoFile.value;
              final existingUrl = controller.existingAttachmentUrl.value;

              if (newPhoto != null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            newPhoto,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: 'Pratinjau foto lampiran baru',
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            tooltip: 'Hapus foto',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed:
                                controller.isBusy ? null : controller.removePhoto,
                          ),
                        ),
                      ],
                    ),
                    if (controller.photoInfo.value.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Dikompres: ${controller.photoInfo.value}',
                        style: t.textTheme.labelSmall
                            ?.copyWith(color: t.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                );
              }

              if (existingUrl != null && existingUrl.isNotEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            existingUrl,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: 'Lampiran foto tiket saat ini',
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 120,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: t.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Gagal memuat foto'),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            tooltip: 'Hapus foto',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed:
                                controller.isBusy ? null : controller.removePhoto,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _PhotoButton(
                          icon: Icons.camera_alt,
                          label: 'Ganti (Kamera)',
                          semanticLabel: 'Ganti foto dengan kamera',
                          onTap: () => controller.pickImage(ImageSource.camera),
                        ),
                        const SizedBox(width: 12),
                        _PhotoButton(
                          icon: Icons.photo_library,
                          label: 'Ganti (Galeri)',
                          semanticLabel: 'Ganti foto dari galeri',
                          onTap: () => controller.pickImage(ImageSource.gallery),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  _PhotoButton(
                    icon: Icons.camera_alt,
                    label: 'Kamera',
                    semanticLabel: 'Ambil foto dengan kamera',
                    onTap: () => controller.pickImage(ImageSource.camera),
                  ),
                  const SizedBox(width: 12),
                  _PhotoButton(
                    icon: Icons.photo_library,
                    label: 'Galeri',
                    semanticLabel: 'Pilih foto dari galeri',
                    onTap: () => controller.pickImage(ImageSource.gallery),
                  ),
                ],
              );
            }),
            const SizedBox(height: 28),
            Obx(() => FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: controller.isBusy ? null : controller.submit,
                  child: Text(
                    controller.isSaving.value ? 'Menyimpan...' : 'Simpan Perubahan',
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label, semanticsLabel: semanticLabel),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
