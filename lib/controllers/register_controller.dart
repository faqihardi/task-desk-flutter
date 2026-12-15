import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/services/auth_service.dart';
import '../models/services/session_service.dart';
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
    if (isLoading.value) return; // cegah double-submit saat request masih jalan

    final dept = isCustomDept.value
        ? customDeptCtrl.text.trim()
        : selectedDept.value;

    isLoading.value = true;
    try {
      await _authService.register(email, pass, name, dept);
      debugPrint('register: sukses');
      if (SessionService.to.isLoggedIn) {
        Get.offAllNamed(
          SessionService.to.isAdmin ? AppRoutes.adminQueue : AppRoutes.home,
        );
        SnackbarHelper.success('Registrasi berhasil. Selamat datang!');
      } else {
        // Email confirmation aktif: belum ada sesi, arahkan ke login.
        SnackbarHelper.success(
          'Registrasi berhasil. Silakan cek email untuk konfirmasi, lalu login.',
        );
        Get.offAllNamed(AppRoutes.login);
      }
    } on AuthFailure catch (e) {
      debugPrint('register: AuthFailure=${e.message}');
      SnackbarHelper.error(e.message);
    } catch (e) {
      // Jaring pengaman: jangan pernah diam tanpa notif.
      debugPrint('register: error tak terduga=$e');
      SnackbarHelper.error('Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() => Get.back();

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    customDeptCtrl.dispose();
    super.onClose();
  }
}