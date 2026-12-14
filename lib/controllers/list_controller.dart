import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_service.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class TicketListController extends GetxController {
  final TicketService _tickets = Get.find();

  final searchController = TextEditingController();
  final tickets = <TicketModel>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;
  final selectedTab = 0.obs; // 0 = Semua, 1 = Aktif, 2 = Selesai
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTickets();
  }

  Future<void> fetchTickets() async {
    isLoading.value = true;
    error.value = '';
    try {
      final uid = SessionService.to.userId.value;
      tickets.value = await _tickets.myTickets(uid);
    } catch (e) {
      error.value = 'Gagal memuat daftar tiket. Silakan coba lagi.';
      SnackbarHelper.error(error.value);
    } finally {
      isLoading.value = false;
    }
  }

  void setTab(int index) {
    selectedTab.value = index;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  List<TicketModel> get filteredTickets {
    final tab = selectedTab.value;
    final query = searchQuery.value.toLowerCase();

    return tickets.where((t) {
      final matchesTab = switch (tab) {
        1 => t.status == AppConstants.sOpen ||
            t.status == AppConstants.sInProgress ||
            t.status == AppConstants.sWaitingInfo,
        2 => t.status == AppConstants.sResolved ||
            t.status == AppConstants.sClosed,
        _ => true,
      };
      if (!matchesTab) return false;
      if (query.isEmpty) return true;
      return t.ticketCode.toLowerCase().contains(query) ||
          t.title.toLowerCase().contains(query);
    }).toList();
  }

  bool get hasActiveFilter =>
      selectedTab.value != 0 || searchQuery.value.isNotEmpty;

  void openDetail(TicketModel ticket) {
    Get.toNamed(AppRoutes.ticketDetail, arguments: ticket.id)
        ?.then((_) => fetchTickets());
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
