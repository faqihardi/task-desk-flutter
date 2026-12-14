import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/create_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/state_views.dart';
import '../models/category_model.dart';

class CreateView extends GetView<CreateController> {
  const CreateView({super.key});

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
          title: Text('Buat Tiket', style: t.textTheme.titleLarge),
        ),
        body: Obx(() {
          if (controller.isLoadingCategories.value) {
            return const AppStateView.loading(message: 'Memuat kategori...');
          }
          if (controller.categoryError.value.isNotEmpty) {
            return AppStateView.error(
              icon: Icons.category_outlined,
              title: 'Kategori tidak tersedia',
              message: controller.categoryError.value,
              onRetry: controller.loadCategories,
            );
          }
          return _CreateForm(controller: controller);
        }),
      ),
    );
  }
}

class _CreateForm extends StatelessWidget {
  final CreateController controller;
  const _CreateForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Form(
      key: controller.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kategori
            Obx(() => DropdownButtonFormField<CategoryModel>(
                  initialValue: controller.selectedCategory.value,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: controller.categories
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c.name)))
                      .toList(),
                  onChanged:
                      controller.isBusy ? null : controller.selectCategory,
                )),
            const SizedBox(height: 16),

            // Prioritas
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
                        label: Text(label,
                            semanticsLabel: 'Prioritas $label'),
                        selected: selected,
                        selectedColor: AppColors.priority(p),
                        labelStyle: t.textTheme.labelSmall?.copyWith(
                          color:
                              selected ? Colors.white : AppColors.priority(p),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: controller.isBusy
                            ? null
                            : (_) => controller.selectPriority(p),
                    );
                  }).toList(),
                )),
            const SizedBox(height: 16),

            // Judul
            TextFormField(
              controller: controller.titleCtrl,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 120,
              validator: controller.validateTitle,
              decoration: const InputDecoration(
                labelText: 'Judul',
                hintText: 'Contoh: Printer lab 3 tidak bisa mencetak',
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 8),

            // Deskripsi
            TextFormField(
              controller: controller.descCtrl,
              minLines: 4,
              maxLines: 8,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              validator: controller.validateDescription,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Jelaskan kendala, lokasi, dan langkah yang '
                    'sudah dicoba',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),

            // Foto (opsional)
            Semantics(
              header: true,
              child: Text('Lampiran Foto (opsional)',
                  style: t.textTheme.titleMedium),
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
                  child: Semantics(
                    liveRegion: true,
                    label: 'Mengompres foto',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text('Mengompres foto...',
                            style: t.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                );
              }
              final photo = controller.photoFile.value;
              if (photo != null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            photo,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: 'Pratinjau foto lampiran',
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            tooltip: 'Hapus foto',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: controller.isBusy
                                ? null
                                : controller.removePhoto,
                          ),
                        ),
                      ],
                    ),
                    if (controller.photoInfo.value.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.compress,
                              size: 14,
                              color: t.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(
                            'Dikompres: ${controller.photoInfo.value}',
                            style: t.textTheme.labelSmall?.copyWith(
                                color: t.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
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

            // Submit
            Obx(() => FilledButton(
                  style:
                      FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: controller.isBusy ? null : controller.submit,
                  child: controller.isLoading.value
                      ? Semantics(
                          liveRegion: true,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: t.colorScheme.onSurface)),
                              const SizedBox(width: 8),
                              Text(controller.isUploading.value
                                  ? 'Mengunggah foto...'
                                  : 'Menyimpan...'),
                            ],
                          ),
                        )
                      : const Text('Kirim Tiket'),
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
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
