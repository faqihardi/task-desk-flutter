import 'package:get/get.dart';

class SnackbarHelper {
  static void success(String msg) => Get.snackbar(
    'Berhasil',
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Get.theme.colorScheme.primaryContainer,
    colorText: Get.theme.colorScheme.onPrimaryContainer,
  );
  static void error(String msg) => Get.snackbar(
    'Gagal',
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Get.theme.colorScheme.errorContainer,
    colorText: Get.theme.colorScheme.onErrorContainer,
  );
}
