import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_routes.dart';
import '../../models/services/session_service.dart';

class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!SessionService.to.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (!SessionService.to.isAdmin) {
      return const RouteSettings(name: AppRoutes.home);
    }
    return null;
  }
}