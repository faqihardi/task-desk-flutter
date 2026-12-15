import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/state_views.dart';
import '../core/widgets/ticket_card.dart';
import '../models/services/session_service.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TaskDesk', style: t.textTheme.titleLarge),
            Obx(
              () => Text(
                'Halo, ${SessionService.to.displayName}!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Semua tiket saya',
            icon: const Icon(Icons.list_alt_outlined),
            onPressed: controller.goToAllTickets,
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline),
            onPressed: controller.goToProfile,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppStateView.loading(message: 'Memuat tiket...');
        }
        if (controller.error.value.isNotEmpty) {
          return AppStateView.error(
            message: controller.error.value,
            onRetry: controller.load,
            onRefresh: controller.refreshData,
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 8),
              _StatsRow(controller: controller, brightness: t.brightness),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Semantics(
                      header: true,
                      child: Text('Tiket Aktif Terbaru',
                          style: t.textTheme.titleMedium),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: controller.goToAllTickets,
                      child: const Text('Lihat Semua',
                          semanticsLabel: 'Lihat semua tiket'),
                    ),
                  ],
                ),
              ),
              if (controller.recent.isEmpty)
                SizedBox(
                  height: 280,
                  child: controller.hasOnlyClosed
                      ? AppStateView.empty(
                          icon: Icons.task_alt,
                          title: 'Semua tiket sudah selesai',
                          message: 'Tidak ada tiket aktif. Riwayat tiket '
                              'bisa dilihat di daftar tiket.',
                          actionLabel: 'Lihat Riwayat',
                          actionIcon: Icons.history,
                          onAction: controller.goToAllTickets,
                        )
                      : AppStateView.empty(
                          title: 'Belum ada tiket',
                          message: 'Ada kendala IT? Ajukan tiket pertama '
                              'Anda lewat tombol "Buat Tiket".',
                        ),
                )
              else
                ...controller.recent.map((ticket) => TicketCard(
                      ticket: ticket,
                      showUpdateDot: controller.hasUnread(ticket),
                      onTap: () => controller.goToDetail(ticket),
                    )),
              const SizedBox(height: 88),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Buat tiket baru',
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
    return Semantics(
      label: '$label: $count tiket',
      excludeSemantics: true,
      child: Container(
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
      ),
    );
  }
}
