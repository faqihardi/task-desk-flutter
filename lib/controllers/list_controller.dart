import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class TicketListController extends GetxController {
  final TicketService _tickets = Get.find();
  final TicketSeenService _seen = Get.find();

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

  Future<void> fetchTickets({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      final uid = SessionService.to.userId.value;
      tickets.value = await _tickets.myTickets(uid);
    } catch (e) {
      if (tickets.isEmpty) {
        error.value =
            'Gagal memuat daftar tiket. Periksa koneksi internet Anda.';
      } else {
        SnackbarHelper.error('Gagal memperbarui daftar tiket.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshTickets() => fetchTickets(silent: true);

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

  bool hasUnread(TicketModel t) => _seen.hasUnreadUpdate(t);

  String get emptyTitle {
    if (searchQuery.value.isNotEmpty) return 'Tidak ada hasil';
    return switch (selectedTab.value) {
      1 => 'Tidak ada tiket aktif',
      2 => 'Belum ada tiket selesai',
      _ => 'Belum ada tiket',
    };
  }

  String get emptyMessage {
    if (searchQuery.value.isNotEmpty) {
      return 'Tidak ada tiket dengan kode atau judul '
          '"${searchQuery.value}".';
    }
    return switch (selectedTab.value) {
      1 => 'Semua tiket Anda sudah diselesaikan.',
      2 => 'Tiket yang sudah Resolved/Closed akan muncul di sini.',
      _ => 'Tiket yang Anda ajukan akan muncul di sini.',
    };
  }

  void openDetail(TicketModel ticket) {
    _seen.markSeen(ticket);
    Get.toNamed(AppRoutes.ticketDetail, arguments: ticket.id)
        ?.then((_) => refreshTickets());
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
