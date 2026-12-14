import 'package:get/get.dart';

import '../models/services/session_service.dart';
import '../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _boot();
  }

  Future<void> _boot() async {
    await SessionService.to.load();
    Get.offAllNamed(
      SessionService.to.isLoggedIn
          ? (SessionService.to.isAdmin
              ? AppRoutes.adminQueue
              : AppRoutes.home)
          : AppRoutes.login,
    );
  }
}