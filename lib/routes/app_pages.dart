import 'package:get/get.dart';

import '../views/admin_queue_view.dart';
import '../views/admin_update_view.dart';
import '../views/create_view.dart';
import '../views/detail_view.dart';
import '../views/edit_ticket_view.dart';
import '../views/home_view.dart';
import '../views/list_view.dart';
import '../views/login_view.dart';
import '../views/profile_view.dart';
import '../views/register_view.dart';
import '../views/splash_view.dart';
import '../routes/middleware/admin_middleware.dart';
import '../routes/middleware/auth_middleware.dart';
import 'app_binding.dart';
import 'app_routes.dart';

abstract class AppPages {
  static const _transition = Transition.fadeIn;
  static const _duration = Duration(milliseconds: 220);

  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.tickets,
      page: () => const TicketListView(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.ticketCreate,
      page: () => const CreateView(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.ticketDetail,
      page: () => const TicketDetailView(),
      binding: TicketDetailBinding(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.ticketEdit,
      page: () => const EditTicketView(),
      binding: EditTicketBinding(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.adminQueue,
      page: () => const AdminQueueView(),
      middlewares: [AdminMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.adminProcess,
      page: () => const AdminUpdateView(),
      binding: AdminUpdateBinding(),
      middlewares: [AdminMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
  ];
}