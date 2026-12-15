import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Hasil kompresi: bytes JPEG siap upload + ukuran sebelum/sesudah.
class CompressedImage {
  final File file;
  final int originalBytes;
  final int compressedBytes;

  const CompressedImage({
    required this.file,
    required this.originalBytes,
    required this.compressedBytes,
  });

  Future<Uint8List> readAsBytes() => file.readAsBytes();
}

class ImageCompressor {
  /// Batas aman setelah kompresi (bucket publik, hemat kuota).
  static const maxBytes = 2 * 1024 * 1024; // 2 MB
  static const _maxDimension = 1280;

  /// Kompres ke JPEG (sisi terpanjang ≤ 1280 px, auto-rotate EXIF, EXIF
  /// dibuang). Output selalu berekstensi `.jpg` agar cocok dengan
  /// `contentType: image/jpeg` di Storage — termasuk input PNG/HEIC/WebP.
  ///
  /// Kualitas diturunkan bertahap bila hasil masih > [maxBytes].
  /// Melempar [ImageTooLargeException] bila tetap terlalu besar.
  static Future<CompressedImage> compress(File file) async {
    final originalBytes = await file.length();
    final dir = file.parent.path;
    final stamp = DateTime.now().millisecondsSinceEpoch;

    File? best;
    final tempFiles = <File>[];
    for (final quality in const [75, 60, 45]) {
      final target = '$dir/td_${stamp}_q$quality.jpg';
      XFile? out;
      try {
        out = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path,
          target,
          quality: quality,
          minWidth: _maxDimension,
          minHeight: _maxDimension,
          format: CompressFormat.jpeg,
          keepExif: false,
        );
      } catch (_) {
        out = null;
      }
      if (out == null) break;
      final f = File(out.path);
      tempFiles.add(f);
      best = f;
      if (await best.length() <= maxBytes) break;
    }

    // Fallback: plugin gagal (format tak didukung) → pakai file asli bila kecil.
    final result = best ?? file;
    for (final f in tempFiles) {
      if (f.path != result.path) {
        try {
          f.delete();
        } catch (_) {
          // Temp yang tak terhapus akan dibersihkan OS.
        }
      }
    }
    final size = await result.length();
    if (size > maxBytes) throw const ImageTooLargeException();

    return CompressedImage(
      file: result,
      originalBytes: originalBytes,
      compressedBytes: size,
    );
  }

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class ImageTooLargeException implements Exception {
  const ImageTooLargeException();
  @override
  String toString() => 'Ukuran foto terlalu besar (maks. 2 MB setelah kompresi).';
}
