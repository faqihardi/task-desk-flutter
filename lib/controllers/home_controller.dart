import 'package:get/get.dart';

import '../models/ticket_model.dart';
import '../models/services/ticket_service.dart';
import '../models/services/session_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../routes/app_routes.dart';

class HomeController extends GetxController {
  final tickets = <TicketModel>[].obs;
  final isLoading = true.obs;

  final TicketService _ticketService = Get.find();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      tickets.value =
          await _ticketService.myTickets(SessionService.to.userId.value);
    } catch (_) {
      SnackbarHelper.error('Gagal memuat data');
    } finally {
      isLoading.value = false;
    }
  }

  int countByStatus(String s) => tickets.where((t) => t.status == s).length;

  List<TicketModel> get recent =>
      tickets.where((t) => t.status != AppConstants.sClosed).take(5).toList();

  void goToCreate() => Get.toNamed(AppRoutes.ticketCreate);
  void goToDetail(TicketModel t) =>
      Get.toNamed(AppRoutes.ticketDetail, arguments: t.id);
  void goToAllTickets() => Get.toNamed(AppRoutes.tickets);
}