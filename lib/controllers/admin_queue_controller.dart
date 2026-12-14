import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/category_model.dart';
import '../models/services/category_service.dart';
import '../models/services/ticket_service.dart';
import '../models/ticket_model.dart';
import '../routes/app_routes.dart';

class AdminQueueController extends GetxController {
  final TicketService _tickets = Get.find();
  final CategoryService _categories = Get.find();

  final tickets = <TicketModel>[].obs;
  final categories = <CategoryModel>[].obs;

  final selectedStatus = RxnString();
  final selectedPriority = RxnString();
  final selectedCategoryId = RxnString();

  final isLoading = true.obs;
  final error = ''.obs;

  bool get hasActiveFilter =>
      selectedStatus.value != null ||
      selectedPriority.value != null ||
      selectedCategoryId.value != null;

  @override
  void onInit() {
    super.onInit();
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
    } catch (_) {
      // Abaikan jika kategori gagal dimuat
    }
  }

  Future<void> fetchQueue({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      tickets.value = await _tickets.queueTickets(
        status: selectedStatus.value,
        priority: selectedPriority.value,
        categoryId: selectedCategoryId.value,
      );
    } catch (_) {
      if (silent && tickets.isNotEmpty) {
        SnackbarHelper.error('Gagal memperbarui antrean tiket.');
      } else {
        error.value =
            'Gagal memuat antrean tiket. Periksa koneksi internet Anda.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshQueue() => fetchQueue(silent: true);

  /// Jumlah tiket OPEN yang belum diambil (untuk ringkasan di header).
  int get unassignedCount => tickets
      .where((t) => t.assignedTo == null && t.status == AppConstants.sOpen)
      .length;

  void setStatus(String? status) {
    selectedStatus.value = status;
    fetchQueue();
  }

  void setPriority(String? priority) {
    selectedPriority.value = priority;
    fetchQueue();
  }

  void setCategory(String? categoryId) {
    selectedCategoryId.value = categoryId;
    fetchQueue();
  }

  void resetFilters() {
    selectedStatus.value = null;
    selectedPriority.value = null;
    selectedCategoryId.value = null;
    fetchQueue();
  }

  void openProcess(TicketModel ticket) {
    Get.toNamed(AppRoutes.adminProcess, arguments: ticket.id)
        ?.then((_) => fetchQueue(silent: true));
  }

  void openProfile() {
    Get.toNamed(AppRoutes.profile);
  }
}
