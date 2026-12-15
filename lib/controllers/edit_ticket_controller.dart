import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/image_compressor.dart';
import '../core/utils/permission_helper.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/category_model.dart';
import '../models/services/category_service.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_service.dart';
import '../models/ticket_model.dart';

class EditTicketController extends GetxController {
  static const titleMin = 5;
  static const descMin = 10;

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final ticket = Rxn<TicketModel>();
  final categories = <CategoryModel>[].obs;
  final selectedCategory = Rxn<CategoryModel>();
  final selectedPriority = AppConstants.pMedium.obs;

  final existingAttachmentUrl = RxnString();
  final photoFile = Rxn<File>();
  final photoInfo = ''.obs;

  final isLoading = true.obs;
  final isSaving = false.obs;
  final isCompressing = false.obs;
  final error = ''.obs;

  final CategoryService _categoryService = Get.find();
  final TicketService _ticketService = Get.find();

  late final String _ticketId;

  bool get isBusy => isSaving.value || isCompressing.value;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is! String || arg.isEmpty) {
      error.value = 'ID tiket tidak valid.';
      isLoading.value = false;
      return;
    }
    _ticketId = arg;
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';
    try {
      final results = await Future.wait([
        _ticketService.detailById(_ticketId),
        _categoryService.active(),
      ]);
      final t = results[0] as TicketModel;
      final cats = results[1] as List<CategoryModel>;

      if (t.requesterId != SessionService.to.userId.value ||
          t.status != AppConstants.sOpen) {
        error.value = 'Tiket ini tidak bisa diedit.';
        return;
      }

      ticket.value = t;
      categories.value = cats;
      titleCtrl.text = t.title;
      descCtrl.text = t.description;
      selectedPriority.value = t.priority;
      existingAttachmentUrl.value = t.attachmentUrl;
      selectedCategory.value =
          cats.firstWhereOrNull((c) => c.id == t.categoryId) ??
              (cats.isNotEmpty ? cats.first : null);
    } catch (_) {
      error.value = 'Gagal memuat data tiket. Coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(CategoryModel? c) {
    if (c != null) selectedCategory.value = c;
  }

  void selectPriority(String p) => selectedPriority.value = p;

  String? validateTitle(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Judul tiket wajib diisi';
    if (s.length < titleMin) return 'Judul minimal $titleMin karakter';
    return null;
  }

  String? validateDescription(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Deskripsi wajib diisi';
    if (s.length < descMin) return 'Jelaskan kendala minimal $descMin karakter';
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
      existingAttachmentUrl.value = null;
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
    existingAttachmentUrl.value = null;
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

    isSaving.value = true;
    try {
      String? attachmentUrl = existingAttachmentUrl.value;
      if (photoFile.value != null) {
        final bytes = await photoFile.value!.readAsBytes();
        attachmentUrl = await _ticketService.uploadTicketAttachment(
          uid: SessionService.to.userId.value,
          ticketId: _ticketId,
          bytes: bytes,
        );
      }

      await _ticketService.updateTicket(
        _ticketId,
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        categoryId: selectedCategory.value!.id,
        priority: selectedPriority.value,
        attachmentUrl: attachmentUrl,
      );

      Get.back(result: true);
      SnackbarHelper.success('Tiket berhasil diperbarui.');
    } catch (e) {
      debugPrint('edit ticket: $e');
      SnackbarHelper.error('Gagal memperbarui tiket. Coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> onWillPop() async {
    if (isSaving.value) return false;
    return true;
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }
}
