import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/image_compressor.dart';
import '../core/utils/permission_helper.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class AdminUpdateController extends GetxController {
  final TicketService _tickets = Get.find();
  final TicketSeenService _seen = Get.find();
  final _picker = ImagePicker();

  final noteController = TextEditingController();
  final ticket = Rxn<TicketModel>();
  final selectedStatus = RxnString();
  final pickedImage = Rxn<File>();
  final pickedImageInfo = ''.obs;

  final isLoading = true.obs;
  final isUploading = false.obs;
  final isCompressing = false.obs;
  final error = ''.obs;

  bool get isBusy => isUploading.value || isCompressing.value;

  String _ticketId = '';

  bool get canAssign =>
      ticket.value != null &&
      ticket.value!.assignedTo == null &&
      ticket.value!.status == AppConstants.sOpen;

  bool get canUpdate =>
      ticket.value != null &&
      ticket.value!.assignedTo != null &&
      ticket.value!.status != AppConstants.sClosed;

  bool get isReadOnly =>
      ticket.value != null && ticket.value!.status == AppConstants.sClosed;

  List<String> get availableStatuses {
    final current = ticket.value?.status;
    return const [
      AppConstants.sInProgress,
      AppConstants.sWaitingInfo,
      AppConstants.sResolved,
    ].where((s) => s != current).toList();
  }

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
    refreshDetail();
  }

  Future<void> refreshDetail() async {
    if (_ticketId.isEmpty) {
      error.value = 'ID tiket tidak valid.';
      isLoading.value = false;
      return;
    }
    final firstLoad = ticket.value == null;
    if (firstLoad) isLoading.value = true;
    error.value = '';
    try {
      final t = await _tickets.detailById(_ticketId);
      ticket.value = t;
      _seen.markSeen(t);
    } catch (_) {
      if (firstLoad) {
        error.value = 'Gagal memuat detail tiket. Silakan coba lagi.';
      } else {
        SnackbarHelper.error('Gagal memperbarui detail tiket.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  void openDetail() {
    Get.toNamed(AppRoutes.ticketDetail, arguments: _ticketId);
  }

  Future<void> assignToMe() async {
    if (!canAssign || isUploading.value) return;
    isUploading.value = true;
    try {
      await _tickets.assign(
        _ticketId,
        SessionService.to.userId.value,
        'Tiket diambil untuk diproses',
      );
      await refreshDetail();
      SnackbarHelper.success('Tiket berhasil diambil.');
    } catch (_) {
      SnackbarHelper.error('Gagal mengambil tiket. Silakan coba lagi.');
    } finally {
      isUploading.value = false;
    }
  }

  void selectStatus(String status) {
    selectedStatus.value = status;
  }

  Future<void> pickImage(ImageSource source) async {
    if (isBusy) return;
    if (source == ImageSource.camera) {
      final granted = await PermissionHelper.ensureCamera();
      if (!granted) {
        SnackbarHelper.error('Izin kamera diperlukan untuk mengambil foto.');
        return;
      }
    }
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;
      isCompressing.value = true;
      final result = await ImageCompressor.compress(File(picked.path));
      pickedImage.value = result.file;
      pickedImageInfo.value =
          '${ImageCompressor.formatSize(result.originalBytes)} → '
          '${ImageCompressor.formatSize(result.compressedBytes)}';
    } on ImageTooLargeException catch (e) {
      SnackbarHelper.error(e.toString());
    } catch (_) {
      SnackbarHelper.error('Gagal memproses gambar. Coba foto lain.');
    } finally {
      isCompressing.value = false;
    }
  }

  void removeImage() {
    pickedImage.value = null;
    pickedImageInfo.value = '';
  }

  Future<void> submitUpdate() async {
    final targetStatus = selectedStatus.value;
    if (targetStatus == null || isUploading.value) return;

    var note = noteController.text.trim();
    final requiresNote = targetStatus == AppConstants.sWaitingInfo ||
        targetStatus == AppConstants.sResolved;
    if (requiresNote && note.isEmpty) {
      SnackbarHelper.error(
        targetStatus == AppConstants.sResolved
            ? 'Catatan solusi wajib diisi.'
            : 'Catatan wajib diisi untuk status Menunggu Info.',
      );
      return;
    }
    if (note.isEmpty) {
      final label = AppConstants.statusLabels[targetStatus] ?? targetStatus;
      note = 'Status diubah menjadi $label';
    }

    isUploading.value = true;
    final hasPhoto = pickedImage.value != null;
    try {
      final bytes = await pickedImage.value?.readAsBytes();
      await _tickets.updateStatus(
        _ticketId,
        SessionService.to.userId.value,
        targetStatus,
        note,
        photoBytes: bytes,
      );
      Get.back(result: true, closeOverlays: true);
      SnackbarHelper.success('Status tiket berhasil diperbarui.');
    } catch (_) {
      SnackbarHelper.error(
        hasPhoto
            ? 'Gagal mengunggah foto atau memperbarui status tiket. Coba lagi.'
            : 'Gagal memperbarui status tiket.',
      );
    } finally {
      isUploading.value = false;
    }
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}
