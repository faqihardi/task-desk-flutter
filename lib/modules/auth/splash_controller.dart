import 'package:get/get.dart';

import '../../core/services/app_session.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _boot();
  }

  Future<void> _boot() async {
    await AppSession.to.load();
    Get.offAllNamed(
      AppSession.to.isLoggedIn ? AppRoutes.home : AppRoutes.login,
    );
  }
}
