import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../models/ticket_model.dart';
import '../models/services/category_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/session_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/image_compressor.dart';
import '../core/utils/permission_helper.dart';
import '../core/utils/snackbar_helper.dart';

class CreateController extends GetxController {
  static const titleMin = 5;
  static const descMin = 10;

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final selectedCategory = Rxn<CategoryModel>();
  final selectedPriority = AppConstants.pMedium.obs;
  final photoFile = Rxn<File>();
  final photoInfo = ''.obs;
  final isLoading = false.obs;
  final isUploading = false.obs;
  final isCompressing = false.obs;

  final categories = <CategoryModel>[].obs;
  final isLoadingCategories = true.obs;
  final categoryError = ''.obs;

  final CategoryService _categoryService = Get.find();
  final TicketService _ticketService = Get.find();

  bool get hasChanges =>
      titleCtrl.text.trim().isNotEmpty ||
      descCtrl.text.trim().isNotEmpty ||
      photoFile.value != null;

  bool get isBusy => isLoading.value || isCompressing.value;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoadingCategories.value = true;
    categoryError.value = '';
    try {
      categories.value = await _categoryService.active();
      if (categories.isEmpty) {
        categoryError.value = 'Belum ada kategori aktif. Hubungi admin.';
      } else {
        selectedCategory.value ??= categories.first;
      }
    } catch (_) {
      categoryError.value = 'Gagal memuat kategori. Periksa koneksi Anda.';
    } finally {
      isLoadingCategories.value = false;
    }
  }

  void selectCategory(CategoryModel? c) {
    if (c != null) selectedCategory.value = c;
  }

  void selectPriority(String p) => selectedPriority.value = p;

  // -- Validasi form (dipanggil oleh TextFormField.validator) --
  String? validateTitle(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Judul tiket wajib diisi';
    if (s.length < titleMin) return 'Judul minimal $titleMin karakter';
    return null;
  }

  String? validateDescription(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Deskripsi wajib diisi';
    if (s.length < descMin) {
      return 'Jelaskan kendala minimal $descMin karakter';
    }
    return null;
  }

  Future<void> pickImage(ImageSource source) async {
    if (isBusy) return;
    if (source == ImageSource.camera) {
      final ok = await PermissionHelper.ensureCamera();
      if (!ok) {
        SnackbarHelper.error('Izin kamera diperlukan untuk mengambil foto.');
        return;
      }
    }
    try {
      final img = await ImagePicker().pickImage(source: source);
      if (img == null) return;
      isCompressing.value = true;
      final result = await ImageCompressor.compress(File(img.path));
      photoFile.value = result.file;
      photoInfo.value =
          '${ImageCompressor.formatSize(result.originalBytes)} → '
          '${ImageCompressor.formatSize(result.compressedBytes)}';
    } on ImageTooLargeException catch (e) {
      SnackbarHelper.error(e.toString());
    } catch (_) {
      SnackbarHelper.error('Gagal memproses foto. Coba foto lain.');
    } finally {
      isCompressing.value = false;
    }
  }

  void removePhoto() {
    photoFile.value = null;
    photoInfo.value = '';
  }

  Future<void> submit() async {
    if (isBusy) return;
    if (selectedCategory.value == null) {
      SnackbarHelper.error('Pilih kategori terlebih dahulu');
      return;
    }
    if (!(formKey.currentState?.validate() ?? false)) {
      SnackbarHelper.error('Periksa kembali isian form');
      return;
    }

    isLoading.value = true;
    isUploading.value = photoFile.value != null;
    try {
      final uid = SessionService.to.userId.value;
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
      final bytes = await photoFile.value?.readAsBytes();
      final created = await _ticketService.submitNew(draft, photoBytes: bytes);

      Get.back(result: true);
      SnackbarHelper.success('Tiket ${created.ticketCode} berhasil dibuat');
    } catch (e) {
      debugPrint('submit ticket: $e');
      SnackbarHelper.error(
        isUploading.value
            ? 'Gagal mengunggah foto atau menyimpan tiket. Coba lagi.'
            : 'Gagal membuat tiket. Periksa koneksi lalu coba lagi.',
      );
    } finally {
      isLoading.value = false;
      isUploading.value = false;
    }
  }

  Future<bool> onWillPop() async {
    if (isLoading.value) return false;
    if (!hasChanges) return true;
    final result = await Get.dialog<bool>(AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
      title: Row(
        children: [
          const Expanded(child: Text('Batalkan?')),
          IconButton(
            tooltip: 'Tutup dialog',
            onPressed: () => Get.back(result: false),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: const Text('Perubahan belum disimpan. Yakin ingin keluar?'),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Lanjut Isi'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Get.back(result: true),
                child: const Text('Keluar'),
              ),
            ),
          ],
        ),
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
