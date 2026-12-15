import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/list_controller.dart';
import '../core/widgets/state_views.dart';
import '../core/widgets/ticket_card.dart';

class TicketListView extends GetView<TicketListController> {
  const TicketListView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tiket Saya'),
          bottom: TabBar(
            onTap: controller.setTab,
            tabs: const [
              Tab(text: 'Semua'),
              Tab(text: 'Aktif'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Obx(
                () => TextField(
                  controller: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari kode tiket atau judul...',
                    prefixIcon: const Icon(Icons.search,
                        semanticLabel: 'Cari'),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: controller.clearSearch,
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const AppStateView.loading(
                      message: 'Memuat daftar tiket...');
                }

                if (controller.error.value.isNotEmpty) {
                  return AppStateView.error(
                    message: controller.error.value,
                    onRetry: controller.fetchTickets,
                    onRefresh: controller.refreshTickets,
                  );
                }

                final items = controller.filteredTickets;
                if (items.isEmpty) {
                  final searching = controller.searchQuery.value.isNotEmpty;
                  return AppStateView.empty(
                    icon: searching ? Icons.search_off : Icons.inbox_outlined,
                    title: controller.emptyTitle,
                    message: controller.emptyMessage,
                    actionLabel: searching ? 'Hapus Pencarian' : null,
                    actionIcon: Icons.clear,
                    onAction: searching ? controller.clearSearch : null,
                    onRefresh: controller.refreshTickets,
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.refreshTickets,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (_, index) {
                      final ticket = items[index];
                      return TicketCard(
                        ticket: ticket,
                        showUpdateDot: controller.hasUnread(ticket),
                        onTap: () => controller.openDetail(ticket),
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
