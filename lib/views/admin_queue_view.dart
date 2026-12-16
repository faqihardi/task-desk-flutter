import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_queue_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/admin_ticket_card.dart';
import '../core/widgets/state_views.dart';
import '../models/services/session_service.dart';

class AdminQueueView extends GetView<AdminQueueController> {
  const AdminQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrean Tiket'),
        actions: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: Obx(
                () => Text(
                  'Halo, ${SessionService.to.displayName}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Profil',
            onPressed: controller.openProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          children: [
            _FilterBar(
              controller: controller,
              brightness: brightness,
            ),
            Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const AppStateView.loading(
                    message: 'Memuat antrean tiket...');
              }

              if (controller.error.value.isNotEmpty) {
                return AppStateView.error(
                  message: controller.error.value,
                  onRetry: controller.fetchQueue,
                  onRefresh: controller.refreshQueue,
                );
              }

              final items = controller.tickets;
              if (items.isEmpty) {
                return controller.hasActiveFilter
                    ? AppStateView.empty(
                        icon: Icons.filter_alt_off_outlined,
                        title: 'Tidak ada hasil',
                        message: 'Tidak ada tiket yang cocok dengan '
                            'filter yang dipilih.',
                        actionLabel: 'Reset Filter',
                        actionIcon: Icons.filter_alt_off,
                        onAction: controller.resetFilters,
                        onRefresh: controller.refreshQueue,
                      )
                    : AppStateView.empty(
                        icon: Icons.celebration_outlined,
                        title: 'Antrean kosong',
                        message: 'Belum ada tiket masuk. Tarik ke bawah '
                            'untuk memuat ulang.',
                        onRefresh: controller.refreshQueue,
                      );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshQueue,
                child: ListView.separated(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final ticket = items[index];
                    return AdminTicketCard(
                      ticket: ticket,
                      showUpdateDot: controller.hasUnread(ticket),
                      onTap: () => controller.openProcess(ticket),
                    );
                  },
                ),
              );
            }),
          ),
        ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final AdminQueueController controller;
  final Brightness brightness;

  const _FilterBar({
    required this.controller,
    required this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller.searchCtrl,
            onChanged: controller.onSearchChanged,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari judul, kode, atau deskripsi...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              suffixIcon: Obx(
                () => controller.searchQuery.value.trim().isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: controller.clearSearch,
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: Obx(() {
              final selected = controller.selectedStatus.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Semua'),
                      selected: selected == null,
                      onSelected: (_) => controller.setStatus(null),
                    ),
                  ),
                  ...AppConstants.statuses.map((s) {
                    final isSelected = selected == s;
                    final label = AppConstants.statusLabels[s] ?? s;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          label,
                          style: isSelected
                              ? textTheme.labelSmall?.copyWith(
                                  color: AppColors.statusOn(s, brightness),
                                )
                              : null,
                        ),
                        selected: isSelected,
                        selectedColor:
                            AppColors.statusContainer(s, brightness),
                        onSelected: (_) =>
                            controller.setStatus(isSelected ? null : s),
                      ),
                    );
                  }),
                ],
              );
            }),
          ),
          const SizedBox(height: 10),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    // key memaksa rebuild agar UI ikut ter-reset saat
                    // "Reset filter" (initialValue hanya dibaca sekali).
                    key: ValueKey('prio-${controller.selectedPriority.value}'),
                    initialValue: controller.selectedPriority.value,
                    decoration: const InputDecoration(
                      labelText: 'Prioritas',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Semua'),
                      ),
                      ...AppConstants.priorities.map(
                        (p) => DropdownMenuItem<String?>(
                          value: p,
                          child: Text(AppConstants.priorityLabels[p] ?? p),
                        ),
                      ),
                    ],
                    onChanged: controller.setPriority,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey('cat-${controller.selectedCategoryId.value}'),
                    initialValue: controller.selectedCategoryId.value,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Semua'),
                      ),
                      ...controller.categories.map(
                        (c) => DropdownMenuItem<String?>(
                          value: c.id,
                          child: Text(
                            c.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: controller.setCategory,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final count = controller.tickets.length;
            final unassigned = controller.unassignedCount;
            return Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      unassigned > 0
                          ? '$count tiket · $unassigned belum diambil'
                          : '$count tiket',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                if (controller.hasActiveFilter)
                  TextButton.icon(
                    onPressed: controller.resetFilters,
                    icon: const Icon(Icons.filter_alt_off, size: 16),
                    label: const Text('Reset filter'),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
