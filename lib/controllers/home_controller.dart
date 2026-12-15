import 'package:get/get.dart';

import '../models/ticket_model.dart';
import '../models/services/ticket_service.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../routes/app_routes.dart';

class HomeController extends GetxController {
  final tickets = <TicketModel>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  final TicketService _ticketService = Get.find();
  final TicketSeenService _seen = Get.find();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// [silent] = muat ulang di latar (mis. setelah kembali dari Create/Detail)
  /// tanpa mengganti layar dengan spinner.
  Future<void> load({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      tickets.value =
          await _ticketService.myTickets(SessionService.to.userId.value);
    } catch (_) {
      if (tickets.isEmpty) {
        error.value = 'Gagal memuat data tiket. Periksa koneksi internet Anda.';
      } else {
        SnackbarHelper.error('Gagal memperbarui data tiket.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() => load(silent: true);

  int countByStatus(String s) => tickets.where((t) => t.status == s).length;

  List<TicketModel> get recent =>
      tickets.where((t) => t.status != AppConstants.sClosed).take(5).toList();

  /// Semua tiket sudah CLOSED → beda pesan dengan "belum pernah buat tiket".
  bool get hasOnlyClosed => tickets.isNotEmpty && recent.isEmpty;

  bool hasUnread(TicketModel t) => _seen.hasUnreadUpdate(t);

  void goToCreate() =>
      Get.toNamed(AppRoutes.ticketCreate)?.then((_) => refreshData());
  void goToDetail(TicketModel t) {
    _seen.markSeen(t);
    Get.toNamed(AppRoutes.ticketDetail, arguments: t.id)
        ?.then((_) => refreshData());
  }
  void goToAllTickets() =>
      Get.toNamed(AppRoutes.tickets)?.then((_) => refreshData());
  void goToProfile() => Get.toNamed(AppRoutes.profile);
}
