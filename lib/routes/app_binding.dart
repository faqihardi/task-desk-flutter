import 'package:get/get.dart';

import '../models/services/supabase_service.dart';
import '../models/services/auth_service.dart';
import '../models/services/ticket_service.dart';
import '../models/services/category_service.dart';
import '../models/services/profile_service.dart';
import '../models/services/session_service.dart';
import '../models/services/ticket_seen_service.dart';
import '../controllers/admin_queue_controller.dart';
import '../controllers/admin_update_controller.dart';
import '../controllers/create_controller.dart';
import '../controllers/detail_controller.dart';
import '../controllers/edit_ticket_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/list_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/register_controller.dart';
import '../controllers/splash_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // services — fenix agar dibuat ulang bila Get.delete dipakai
    Get.lazyPut(() => SupabaseService(), fenix: true);
    Get.lazyPut(() => AuthService(Get.find()), fenix: true);
    Get.lazyPut(() => TicketService(Get.find()), fenix: true);
    Get.lazyPut(() => CategoryService(Get.find()), fenix: true);
    Get.lazyPut(() => ProfileService(Get.find()), fenix: true);
    Get.put(SessionService(), permanent: true);
    Get.put(TicketSeenService(), permanent: true);

    // controllers
    Get.put(SplashController());
    Get.lazyPut(() => LoginController(), fenix: true);
    Get.lazyPut(() => RegisterController(), fenix: true);
    Get.lazyPut(() => HomeController(), fenix: true);
    Get.lazyPut(() => CreateController(), fenix: true);
    Get.lazyPut(() => TicketListController(), fenix: true);
    Get.lazyPut(() => AdminQueueController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
  }
}

/// Detail & proses tiket didaftarkan per-route (bukan fenix) supaya tiap
/// navigasi membaca `Get.arguments` baru dan `onClose` selalu dipanggil saat
/// pop — mencegah tiket lama + channel realtime bocor.
class TicketDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(TicketDetailController());
  }
}

class AdminUpdateBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AdminUpdateController());
  }
}

class EditTicketBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(EditTicketController());
  }
}