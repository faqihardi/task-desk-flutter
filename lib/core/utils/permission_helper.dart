import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  /// Kamera perlu izin runtime HANYA karena kita deklarasi CAMERA di manifest.
  static Future<bool> ensureCamera() async =>
      (await Permission.camera.request()).isGranted;

  /// Galeri memakai photo picker sistem → tidak perlu izin storage.
}
