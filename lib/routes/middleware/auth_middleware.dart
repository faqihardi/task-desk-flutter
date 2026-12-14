import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_routes.dart';
import '../../models/services/session_service.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) => SessionService.to.isLoggedIn
      ? null
      : const RouteSettings(name: AppRoutes.login);
}