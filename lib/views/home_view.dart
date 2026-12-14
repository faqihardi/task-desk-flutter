import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/ticket_card.dart';
import '../routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('TaskDesk', style: t.textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Get.toNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            children: [
              const SizedBox(height: 8),
              _StatsRow(controller: controller, brightness: t.brightness),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text('Tiket Terbaru',
                        style: t.textTheme.titleMedium),
                    const Spacer(),
                    TextButton(
                      onPressed: controller.goToAllTickets,
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
              ),
              if (controller.recent.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 64, color: t.colorScheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text('Belum ada tiket',
                          style: t.textTheme.bodyLarge?.copyWith(
                              color: t.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                )
              else
                ...controller.recent.map((ticket) => TicketCard(
                      ticket: ticket,
                      onTap: () => controller.goToDetail(ticket),
                    )),
              const SizedBox(height: 80),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.goToCreate,
        icon: const Icon(Icons.add),
        label: const Text('Buat Tiket'),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final HomeController controller;
  final Brightness brightness;
  const _StatsRow({required this.controller, required this.brightness});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final all = controller.tickets.length;
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _StatCard(
              label: 'Semua',
              count: all,
              color: t.colorScheme.primaryContainer,
              textColor: t.colorScheme.onPrimaryContainer),
          ...AppConstants.statuses.map((s) => _StatCard(
                label: AppConstants.statusLabels[s] ?? s,
                count: controller.countByStatus(s),
                color: AppColors.statusContainer(s, brightness),
                textColor: AppColors.statusOn(s, brightness),
              )),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color textColor;
  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      width: 88,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(count.toString(),
              style: t.textTheme.headlineSmall?.copyWith(color: textColor)),
          Text(label,
              style: t.textTheme.labelSmall?.copyWith(color: textColor),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}