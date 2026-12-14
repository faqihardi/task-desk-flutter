import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/services/auth_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/snackbar_helper.dart';
import '../routes/app_routes.dart';

class RegisterController extends GetxController {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final customDeptCtrl = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final selectedDept = AppConstants.departments.first.obs;
  final isCustomDept = false.obs;

  final AuthService _authService = Get.find();

  void togglePassword() => obscurePassword.toggle();

  void onDeptChanged(String? val) {
    if (val == null) return;
    selectedDept.value = val;
    isCustomDept.value = val == 'Lainnya';
  }

  Future<void> register() async {
    final name = nameCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final pass = passwordCtrl.text;
    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      SnackbarHelper.error('Semua field wajib diisi');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      SnackbarHelper.error('Format email tidak valid');
      return;
    }
    if (pass.length < 6) {
      SnackbarHelper.error('Password minimal 6 karakter');
      return;
    }
    if (isCustomDept.value && customDeptCtrl.text.trim().isEmpty) {
      SnackbarHelper.error('Nama departemen wajib diisi');
      return;
    }

    final dept = isCustomDept.value
        ? customDeptCtrl.text.trim()
        : selectedDept.value;

    isLoading.value = true;
    try {
      await _authService.register(email, pass, name, dept);
      SnackbarHelper.success('Registrasi berhasil. Silakan login.');
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      SnackbarHelper.error('Registrasi gagal. Coba email lain.');
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() => Get.offAllNamed(AppRoutes.login);

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    customDeptCtrl.dispose();
    super.onClose();
  }
}