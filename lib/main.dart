import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initializeDateFormatting('id_ID', null);
  await Supabase.initialize(
    url: dotenv.env[AppConstants.envUrl]!,
    publishableKey: dotenv.env[AppConstants.envAnonKey]!,
  );
  runApp(const TaskDeskApp());
}

class TaskDeskApp extends StatelessWidget {
  const TaskDeskApp({super.key});
  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'TaskDesk',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    initialBinding: AppBinding(),
    initialRoute: AppRoutes.splash,
    getPages: AppPages.pages,
  );
}