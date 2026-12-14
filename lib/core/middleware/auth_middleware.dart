import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../services/app_session.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) => AppSession.to.isLoggedIn
      ? null
      : const RouteSettings(name: AppRoutes.login);
}
