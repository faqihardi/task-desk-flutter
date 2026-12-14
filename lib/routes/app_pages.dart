import 'package:get/get.dart';

import '../core/middleware/admin_middleware.dart';
import '../core/middleware/auth_middleware.dart';
import '../core/widgets/placeholder_view.dart';
import '../modules/auth/splash_binding.dart';
import '../modules/auth/splash_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static const _transition = Transition.rightToLeft;
  static const _duration = Duration(milliseconds: 300);

  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const PlaceholderView(title: 'Login'),
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const PlaceholderView(title: 'Register'),
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const PlaceholderView(title: 'Home'),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.tickets,
      page: () => const PlaceholderView(title: 'My Tickets'),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.ticketCreate,
      page: () => const PlaceholderView(title: 'Create Ticket'),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.ticketDetail,
      page: () => const PlaceholderView(title: 'Ticket Detail'),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.adminQueue,
      page: () => const PlaceholderView(title: 'Admin Queue'),
      middlewares: [AdminMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.adminProcess,
      page: () => const PlaceholderView(title: 'Admin Process'),
      middlewares: [AdminMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const PlaceholderView(title: 'Profile'),
      middlewares: [AuthMiddleware()],
      transition: _transition,
      transitionDuration: _duration,
    ),
  ];
}
