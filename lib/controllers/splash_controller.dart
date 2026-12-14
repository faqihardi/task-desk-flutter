import 'package:get/get.dart';

import '../models/services/session_service.dart';
import '../routes/app_routes.dart';

class SplashController extends GetxController {
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _boot();
  }

  Future<void> retry() => _boot();

  Future<void> _boot() async {
    error.value = '';
    try {
      await SessionService.to.load();
      Get.offAllNamed(
        SessionService.to.isLoggedIn
            ? (SessionService.to.isAdmin
                ? AppRoutes.adminQueue
                : AppRoutes.home)
            : AppRoutes.login,
      );
    } catch (_) {
      error.value =
          'Tidak dapat memeriksa sesi akun. Periksa koneksi internet Anda.';
    }
  }
}
