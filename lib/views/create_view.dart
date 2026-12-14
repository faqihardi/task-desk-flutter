import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/create_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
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
        body: Obx(() => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kategori dropdown
              Obx(() => DropdownButtonFormField<CategoryModel>(
                initialValue: controller.selectedCategory.value,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: controller.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (CategoryModel? v) {
                  if (v != null) controller.selectedCategory.value = v;
                },
              )),
              const SizedBox(height: 16),

              // Prioritas
              Text('Prioritas', style: t.textTheme.titleMedium),
              const SizedBox(height: 8),
              Obx(() => Wrap(
                spacing: 8,
                children: AppConstants.priorities.map((p) {
                  final selected = controller.selectedPriority.value == p;
                  return ChoiceChip(
                    label: Text(AppConstants.priorityLabels[p] ?? p),
                    selected: selected,
                    selectedColor: AppColors.priority(p),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.priority(p),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => controller.selectedPriority.value = p,
                  );
                }).toList(),
              )),
              const SizedBox(height: 16),

              // Judul
              TextField(
                controller: controller.titleCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 16),

              // Deskripsi
              TextField(
                controller: controller.descCtrl,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Foto (opsional)
              Text('Lampiran Foto (opsional)',
                  style: t.textTheme.titleMedium),
              const SizedBox(height: 8),
              Obx(() {
                final photo = controller.photoFile.value;
                if (photo != null) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(photo,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton.filled(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: controller.removePhoto,
                        ),
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    _PhotoButton(
                      icon: Icons.camera_alt,
                      label: 'Kamera',
                      onTap: () =>
                          controller.pickImage(ImageSource.camera),
                    ),
                    const SizedBox(width: 12),
                    _PhotoButton(
                      icon: Icons.photo_library,
                      label: 'Galeri',
                      onTap: () =>
                          controller.pickImage(ImageSource.gallery),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 28),

              // Submit
              Obx(() => FilledButton(
                onPressed:
                    controller.isLoading.value ? null : controller.submit,
                child: controller.isLoading.value
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white)),
                          const SizedBox(width: 8),
                          Text(controller.isUploading.value
                              ? 'Mengunggah...'
                              : 'Menyimpan...'),
                        ],
                      )
                    : const Text('Kirim Tiket'),
              )),
            ],
          ),
        )),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}