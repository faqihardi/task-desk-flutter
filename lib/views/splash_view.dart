import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';
import '../core/widgets/state_views.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.error.value.isNotEmpty) {
            return AppStateView.error(
              title: 'Gagal Memulai Aplikasi',
              message: controller.error.value,
              onRetry: controller.retry,
            );
          }
          return Center(
            child: Semantics(
              liveRegion: true,
              label: 'Memuat sesi TaskDesk',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.support_agent,
                      size: 64,
                      color: t.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('TaskDesk', style: t.textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
