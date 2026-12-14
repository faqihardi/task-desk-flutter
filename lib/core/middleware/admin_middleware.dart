import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../services/app_session.dart';

class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!AppSession.to.isLoggedIn)
      return const RouteSettings(name: AppRoutes.login);
    if (!AppSession.to.isAdmin)
      return const RouteSettings(name: AppRoutes.home);
    return null;
  }
}
