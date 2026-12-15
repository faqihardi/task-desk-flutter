import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../models/ticket_log_model.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class TicketDetailController extends GetxController {
  final TicketService _tickets = Get.find();
  final TicketSeenService _seen = Get.find();

  final commentController = TextEditingController();
  final ticket = Rxn<TicketModel>();
  final logs = <TicketLogModel>[].obs;
  final isLoading = true.obs;
  final isSending = false.obs;
  final isClosing = false.obs;
  final isSavingEdit = false.obs;
  final error = ''.obs;

  String _ticketId = '';
  Future<void> Function()? _unsubscribe;

  bool get canComment =>
      ticket.value != null && ticket.value!.status != AppConstants.sClosed;

  bool get canClose =>
      ticket.value != null &&
      ticket.value!.status == AppConstants.sResolved &&
      ticket.value!.requesterId == SessionService.to.userId.value;

  bool get canEdit =>
      ticket.value != null &&
      ticket.value!.status == AppConstants.sOpen &&
      ticket.value!.requesterId == SessionService.to.userId.value;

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
    _initLoad();
  }

  Future<void> _initLoad() async {
    await refreshDetail();
  }

  void _ensureSubscribed() {
    _unsubscribe ??= _tickets.watchTicket(
      _ticketId,
      onLogsChanged: _reloadQuietly,
      onTicketChanged: _reloadQuietly,
    );
  }

  Future<void> refreshDetail() async {
    if (_ticketId.isEmpty) {
      error.value = 'ID tiket tidak valid.';
      isLoading.value = false;
      return;
    }
    // Spinner layar penuh hanya saat belum ada data; pull-to-refresh tetap
    // menampilkan konten lama + indikator RefreshIndicator.
    final firstLoad = ticket.value == null;
    if (firstLoad) isLoading.value = true;
    error.value = '';
    try {
      final results = await Future.wait([
        _tickets.detailById(_ticketId),
        _tickets.detailLogs(_ticketId),
      ]);
      final t = results[0] as TicketModel;
      ticket.value = t;
      logs.value = results[1] as List<TicketLogModel>;
      _seen.markSeen(t);
      _ensureSubscribed();
    } catch (_) {
      if (firstLoad) {
        error.value =
            'Tiket tidak ditemukan atau Anda tidak memiliki akses untuk melihatnya.';
      } else {
        SnackbarHelper.error('Gagal memperbarui detail tiket.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _reloadQuietly() async {
    try {
      final results = await Future.wait([
        _tickets.detailById(_ticketId),
        _tickets.detailLogs(_ticketId),
      ]);
      final t = results[0] as TicketModel;
      ticket.value = t;
      logs.value = results[1] as List<TicketLogModel>;
      _seen.markSeen(t);
    } catch (_) {
      // Abaikan error sinkronisasi latar belakang
    }
  }

  Future<void> sendComment() async {
    if (!canComment || isSending.value) return;
    final text = commentController.text.trim();
    if (text.isEmpty) {
      SnackbarHelper.error('Komentar tidak boleh kosong.');
      return;
    }

    isSending.value = true;
    try {
      await _tickets.addComment(
        _ticketId,
        SessionService.to.userId.value,
        text,
      );
      commentController.clear();
      await _reloadQuietly();
      SnackbarHelper.success('Komentar berhasil dikirim.');
    } catch (_) {
      SnackbarHelper.error('Gagal mengirim komentar. Silakan coba lagi.');
    } finally {
      isSending.value = false;
    }
  }

  void openEdit() {
    if (!canEdit) return;
    Get.toNamed(AppRoutes.ticketEdit, arguments: _ticketId)
        ?.then((result) {
      if (result == true) _reloadQuietly();
    });
  }

  Future<void> openCloseDialog() async {
    if (!canClose || isClosing.value) return;
    final selectedRating = 0.obs;

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
        title: Row(
          children: [
            const Expanded(child: Text('Tutup Tiket')),
            IconButton(
              tooltip: 'Tutup dialog',
              onPressed: () => Get.back(result: false),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Berikan penilaian untuk penyelesaian tiket ini sebelum menutupnya:',
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final filled = star <= selectedRating.value;
                  return IconButton(
                    tooltip: 'Beri rating $star bintang',
                    onPressed: () => selectedRating.value = star,
                    icon: Icon(
                      filled ? Icons.star : Icons.star_border,
                      color: filled ? Colors.amber : null,
                      size: 32,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                  () => FilledButton(
                    onPressed: selectedRating.value > 0
                        ? () => Get.back(result: true)
                        : null,
                    child: const Text('Tutup Tiket'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed != true || selectedRating.value < 1) return;

    isClosing.value = true;
    try {
      await _tickets.close(
        _ticketId,
        SessionService.to.userId.value,
        selectedRating.value,
      );
      await refreshDetail();
      SnackbarHelper.success('Tiket berhasil ditutup.');
    } catch (_) {
      SnackbarHelper.error('Gagal menutup tiket. Silakan coba lagi.');
    } finally {
      isClosing.value = false;
    }
  }

  @override
  void onClose() {
    _unsubscribe?.call();
    commentController.dispose();
    super.onClose();
  }
}
