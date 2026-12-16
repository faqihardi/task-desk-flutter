import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/category_model.dart';
import '../models/services/category_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class AdminQueueController extends GetxController {
  final TicketService _tickets = Get.find();
  final CategoryService _categories = Get.find();
  final TicketSeenService _seen = Get.find();

  final tickets = <TicketModel>[].obs;
  final categories = <CategoryModel>[].obs;

  final selectedStatus = RxnString();
  final selectedPriority = RxnString();
  final selectedCategoryId = RxnString();
  final searchCtrl = TextEditingController();
  final searchQuery = ''.obs;

  final isLoading = true.obs;
  final error = ''.obs;
  Worker? _searchDebounce;

  bool get hasActiveFilter =>
      selectedStatus.value != null ||
      selectedPriority.value != null ||
      selectedCategoryId.value != null ||
      searchQuery.value.trim().isNotEmpty;

  bool hasUnread(TicketModel t) => _seen.hasUnreadUpdate(t);

  @override
  void onInit() {
    super.onInit();
    _searchDebounce = debounce<String>(
      searchQuery,
      (_) => fetchQueue(),
      time: const Duration(milliseconds: 400),
    );
    _initLoad();
  }

  Future<void> _initLoad() async {
    await Future.wait([
      _loadCategories(),
      fetchQueue(),
    ]);
  }

  Future<void> _loadCategories() async {
    try {
      categories.value = await _categories.active();
    } catch (e) {
      debugPrint('admin queue: gagal muat kategori: $e');
    }
  }

  int _req = 0;

  Future<void> fetchQueue({bool silent = false}) async {
    final req = ++_req;
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      final result = await _tickets.queueTickets(
        status: selectedStatus.value,
        priority: selectedPriority.value,
        categoryId: selectedCategoryId.value,
        search: searchQuery.value.trim(),
      );
      if (req != _req) return; // abaikan respons basi dari request filter lama
      tickets.value = result;
    } catch (_) {
      if (req != _req) return;
      if (silent && tickets.isNotEmpty) {
        SnackbarHelper.error('Gagal memperbarui antrean tiket.');
      } else {
        error.value =
            'Gagal memuat antrean tiket. Periksa koneksi internet Anda.';
      }
    } finally {
      if (req == _req) isLoading.value = false;
    }
  }

  Future<void> refreshQueue() => fetchQueue(silent: true);

  /// Jumlah tiket OPEN yang belum diambil (untuk ringkasan di header).
  int get unassignedCount => tickets
      .where((t) => t.assignedTo == null && t.status == AppConstants.sOpen)
      .length;

  void setStatus(String? status) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedStatus.value = status;
    fetchQueue();
  }

  void setPriority(String? priority) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedPriority.value = priority;
    fetchQueue();
  }

  void setCategory(String? categoryId) {
    FocusManager.instance.primaryFocus?.unfocus();
    selectedCategoryId.value = categoryId;
    fetchQueue();
  }

  void resetFilters() {
    FocusManager.instance.primaryFocus?.unfocus();
    searchCtrl.clear();
    searchQuery.value = '';
    selectedStatus.value = null;
    selectedPriority.value = null;
    selectedCategoryId.value = null;
    fetchQueue();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    searchCtrl.clear();
    searchQuery.value = '';
    // debounce worker akan memicu fetchQueue.
  }

  void openProcess(TicketModel ticket) {
    FocusManager.instance.primaryFocus?.unfocus();
    _seen.markSeen(ticket);
    Get.toNamed(AppRoutes.adminProcess, arguments: ticket.id)
        ?.then((_) => fetchQueue(silent: true));
  }

  void openProfile() {
    Get.toNamed(AppRoutes.profile);
  }

  @override
  void onClose() {
    _searchDebounce?.dispose();
    searchCtrl.dispose();
    super.onClose();
  }
}
