import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_queue_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/admin_ticket_card.dart';

class AdminQueueView extends GetView<AdminQueueController> {
  const AdminQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrean Tiket'),
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: controller.openProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            controller: controller,
            brightness: brightness,
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.error.value.isNotEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.fetchQueue,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: colorScheme.error,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  controller.error.value,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 48),
                                  ),
                                  onPressed: controller.fetchQueue,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final items = controller.tickets;
              if (items.isEmpty) {
                final emptyText = controller.hasActiveFilter
                    ? 'Tidak ada hasil untuk filter ini.'
                    : 'Antrean kosong.';
                return RefreshIndicator(
                  onRefresh: controller.fetchQueue,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 48,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  emptyText,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchQueue,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final ticket = items[index];
                    return AdminTicketCard(
                      ticket: ticket,
                      onTap: () => controller.openProcess(ticket),
                    );
                  },
                ),
              );
            }),
          ),
        ],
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
            return Row(
              children: [
                Text(
                  '$count tiket',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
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
