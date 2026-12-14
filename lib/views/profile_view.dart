import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/widgets/state_views.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          Obx(() {
            if (controller.profile.value == null) return const SizedBox.shrink();
            final editing = controller.isEditing.value;
            return TextButton(
              onPressed:
                  controller.isSaving.value ? null : controller.toggleEdit,
              child: Text(
                editing ? 'Batal' : 'Edit',
                semanticsLabel: editing ? 'Batal edit profil' : 'Edit profil',
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppStateView.loading(message: 'Memuat profil...');
        }

        if (controller.error.value.isNotEmpty ||
            controller.profile.value == null) {
          return AppStateView.error(
            message: controller.error.value.isNotEmpty
                ? controller.error.value
                : 'Profil tidak ditemukan.',
            onRetry: controller.fetchProfile,
            onRefresh: controller.refreshProfile,
          );
        }

        final user = controller.profile.value!;
        final roleLabel = user.role == 'admin' ? 'Admin' : 'Requester';

        return RefreshIndicator(
          onRefresh: controller.refreshProfile,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    Semantics(
                      label: 'Avatar ${user.fullName.isEmpty ? user.email : user.fullName}',
                      excludeSemantics: true,
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Text(
                          _initials(user.fullName),
                          style: textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'Peran: $roleLabel',
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          roleLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (!controller.isEditing.value) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileItem(
                          label: 'Nama Lengkap',
                          value: user.fullName.isEmpty ? '-' : user.fullName,
                        ),
                        const Divider(height: 24),
                        _ProfileItem(label: 'Email', value: user.email),
                        const Divider(height: 24),
                        _ProfileItem(
                          label: 'Departemen',
                          value:
                              user.department.isEmpty ? '-' : user.department,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: controller.nameController,
                          enabled: !controller.isSaving.value,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: ValueKey(controller.selectedDepartment.value),
                          initialValue: controller.selectedDepartment.value,
                          decoration: const InputDecoration(
                            labelText: 'Departemen',
                            prefixIcon: Icon(Icons.business_outlined),
                          ),
                          items: AppConstants.departments
                              .map(
                                (d) =>
                                    DropdownMenuItem(value: d, child: Text(d)),
                              )
                              .toList(),
                          onChanged: controller.isSaving.value
                              ? null
                              : controller.setDepartment,
                        ),
                        if (controller.isOtherDepartment) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: controller.customDepartmentController,
                            enabled: !controller.isSaving.value,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama Departemen',
                              prefixIcon: Icon(Icons.edit_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: controller.isSaving.value
                              ? null
                              : controller.saveProfile,
                          child: Text(
                            controller.isSaving.value
                                ? 'Menyimpan...'
                                : 'Simpan',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                onPressed: controller.confirmLogout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Keluar',
                  semanticsLabel: 'Keluar dari akun',
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
