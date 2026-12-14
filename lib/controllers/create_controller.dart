import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../models/ticket_model.dart';
import '../models/services/category_service.dart';
import '../models/services/supabase_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/session_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/image_compressor.dart';
import '../core/utils/permission_helper.dart';
import '../core/utils/snackbar_helper.dart';

class CreateController extends GetxController {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final selectedCategory = Rxn<CategoryModel>();
  final selectedPriority = AppConstants.pMedium.obs;
  final photoFile = Rxn<File>();
  final isLoading = false.obs;

  final CategoryService _categoryService = Get.find();
  final TicketService _ticketService = Get.find();
  final SupabaseService _supabaseService = Get.find();

  final categories = <CategoryModel>[].obs;
  final isUploading = false.obs;

  bool get hasChanges =>
      titleCtrl.text.isNotEmpty ||
      descCtrl.text.isNotEmpty ||
      photoFile.value != null;

  @override
  void onInit() {
    super.onInit();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      categories.value = await _categoryService.active();
      if (categories.isNotEmpty) selectedCategory.value = categories.first;
    } catch (_) {
      SnackbarHelper.error('Gagal memuat kategori');
    }
  }

  Future<void> pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final ok = await PermissionHelper.ensureCamera();
      if (!ok) return;
    }
    final picker = ImagePicker();
    final img = await picker.pickImage(source: source, imageQuality: 80);
    if (img == null) return;
    final file = File(img.path);
    photoFile.value = await ImageCompressor.compress(file);
  }

  void removePhoto() => photoFile.value = null;

  Future<void> submit() async {
    if (selectedCategory.value == null) {
      SnackbarHelper.error('Pilih kategori terlebih dahulu');
      return;
    }
    if (titleCtrl.text.trim().isEmpty) {
      SnackbarHelper.error('Judul tiket wajib diisi');
      return;
    }

    isLoading.value = true;
    try {
      final uid = SessionService.to.userId.value;

      // buat tiket dulu agar dapat ID
      final draft = TicketModel(
        id: '',
        ticketCode: '',
        requesterId: uid,
        categoryId: selectedCategory.value!.id,
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        priority: selectedPriority.value,
        status: AppConstants.sOpen,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await _ticketService.create(draft);

      // upload foto bila ada (pakai ID tiket yang sudah jadi)
      if (photoFile.value != null) {
        isUploading.value = true;
        final bytes = await photoFile.value!.readAsBytes();
        await _supabaseService.uploadAttachment(
          uid: uid,
          ticketId: created.id,
          bytes: bytes,
        );
        isUploading.value = false;
      }

      SnackbarHelper.success(
          'Tiket ${created.ticketCode} berhasil dibuat');
      Get.back();
    } catch (_) {
      SnackbarHelper.error('Gagal membuat tiket');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> onWillPop() async {
    if (!hasChanges) return true;
    final result = await Get.dialog<bool>(AlertDialog(
      title: const Text('Batalkan?'),
      content:
          const Text('Perubahan belum disimpan. Yakin ingin keluar?'),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Lanjut Isi')),
        TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Keluar')),
      ],
    ));
    return result ?? false;
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }
}