import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/services/auth_service.dart';
import '../models/services/session_service.dart';
import '../core/utils/snackbar_helper.dart';
import '../routes/app_routes.dart';

class LoginController extends GetxController {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  final AuthService _authService = Get.find();

  void togglePassword() => obscurePassword.toggle();

  Future<void> login() async {
    final email = emailCtrl.text.trim();
    final pass = passwordCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      SnackbarHelper.error('Email dan password wajib diisi');
      return;
    }
    if (isLoading.value) return; // cegah double-submit saat request masih jalan

    isLoading.value = true;
    try {
      await _authService.login(email, pass);
      Get.offAllNamed(
        SessionService.to.isAdmin ? AppRoutes.adminQueue : AppRoutes.home,
      );
    } on AuthFailure catch (e) {
      SnackbarHelper.error(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() => Get.toNamed(AppRoutes.register);

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}