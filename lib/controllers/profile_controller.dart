import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../models/services/auth_service.dart';
import '../models/services/profile_service.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import 'admin_queue_controller.dart';
import 'home_controller.dart';
import 'list_controller.dart';

class ProfileController extends GetxController {
  final ProfileService _profiles = Get.find();
  final AuthService _auth = Get.find();

  final nameController = TextEditingController();
  final customDepartmentController = TextEditingController();

  final profile = Rxn<UserModel>();
  final selectedDepartment = AppConstants.departments.first.obs;
  final isLoading = true.obs;
  final isEditing = false.obs;
  final isSaving = false.obs;
  final error = ''.obs;

  bool get isOtherDepartment => selectedDepartment.value == 'Lainnya';

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      final user = await _profiles.byId(SessionService.to.userId.value);
      profile.value = user;
      _syncForm(user);
    } catch (_) {
      if (silent && profile.value != null) {
        SnackbarHelper.error('Gagal memperbarui profil.');
      } else {
        error.value = 'Gagal memuat profil. Periksa koneksi internet Anda.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshProfile() => fetchProfile(silent: true);

  void _syncForm(UserModel user) {
    nameController.text = user.fullName;
    if (AppConstants.departments.contains(user.department)) {
      selectedDepartment.value = user.department;
      customDepartmentController.clear();
    } else {
      selectedDepartment.value = 'Lainnya';
      customDepartmentController.text = user.department;
    }
  }

  void toggleEdit() {
    if (isEditing.value) {
      if (profile.value != null) _syncForm(profile.value!);
      isEditing.value = false;
    } else {
      if (profile.value != null) _syncForm(profile.value!);
      isEditing.value = true;
    }
  }

  void setDepartment(String? value) {
    if (value != null) selectedDepartment.value = value;
  }

  Future<void> saveProfile() async {
    final name = nameController.text.trim();
    final dept = isOtherDepartment
        ? customDepartmentController.text.trim()
        : selectedDepartment.value;

    if (name.isEmpty) {
      SnackbarHelper.error('Nama lengkap wajib diisi.');
      return;
    }
    if (dept.isEmpty) {
      SnackbarHelper.error('Departemen wajib diisi.');
      return;
    }

    if (isSaving.value) return;
    isSaving.value = true;
    try {
      await _profiles.update(SessionService.to.userId.value, {
        'full_name': name,
        'department': dept,
      });
      SessionService.to.fullName.value = name;
      await fetchProfile();
      isEditing.value = false;
      SnackbarHelper.success('Profil berhasil diperbarui.');
    } catch (_) {
      SnackbarHelper.error('Gagal menyimpan profil. Silakan coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> confirmLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
        title: Row(
          children: [
            const Expanded(child: Text('Keluar')),
            IconButton(
              tooltip: 'Tutup dialog',
              onPressed: () => Get.back(result: false),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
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
                child: FilledButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('Keluar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await _auth.logout();
      _resetDataControllers();
      Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      SnackbarHelper.error('Gagal keluar. Silakan coba lagi.');
    }
  }

  /// Buang controller yang menyimpan data user agar akun berikutnya yang login
  /// di perangkat yang sama tidak melihat tiket/profil user sebelumnya.
  void _resetDataControllers() {
    if (Get.isRegistered<TicketSeenService>()) {
      Get.find<TicketSeenService>().clear();
    }
    if (Get.isRegistered<HomeController>()) {
      Get.delete<HomeController>(force: true);
    }
    if (Get.isRegistered<TicketListController>()) {
      Get.delete<TicketListController>(force: true);
    }
    if (Get.isRegistered<AdminQueueController>()) {
      Get.delete<AdminQueueController>(force: true);
    }
    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    customDepartmentController.dispose();
    super.onClose();
  }
}
