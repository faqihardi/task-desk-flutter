import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/register_controller.dart';
import '../core/constants/app_constants.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.person_add, size: 64, color: t.colorScheme.primary),
                const SizedBox(height: 8),
                Text('Buat Akun',
                    textAlign: TextAlign.center,
                    style: t.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('Daftar untuk mengajukan tiket',
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyMedium?.copyWith(
                        color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 32),
                TextField(
                  controller: controller.nameCtrl,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller.emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Obx(() => TextField(
                  controller: controller.passwordCtrl,
                  obscureText: controller.obscurePassword.value,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(controller.obscurePassword.value
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: controller.togglePassword,
                    ),
                  ),
                )),
                const SizedBox(height: 16),
                Obx(() => DropdownButtonFormField<String>(
                  initialValue: controller.selectedDept.value,
                  decoration: const InputDecoration(
                    labelText: 'Departemen',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  items: AppConstants.departments
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: controller.onDeptChanged,
                )),
                Obx(() => controller.isCustomDept.value
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: TextField(
                          controller: controller.customDeptCtrl,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Departemen',
                            prefixIcon: Icon(Icons.edit_outlined),
                          ),
                        ),
                      )
                    : const SizedBox.shrink()),
                const SizedBox(height: 24),
                Obx(() => FilledButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.register,
                  child: controller.isLoading.value
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Daftar'),
                )),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Sudah punya akun? ',
                        style: t.textTheme.bodyMedium),
                    GestureDetector(
                      onTap: controller.goToLogin,
                      child: Text('Masuk',
                          style: t.textTheme.bodyMedium?.copyWith(
                              color: t.colorScheme.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}