import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressor {
  static Future<File> compress(File file) async {
    final name = file.uri.pathSegments.last;
    final out = '${file.parent.path}/cmp_$name';
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      out,
      quality: 70,
      minWidth: 1280,
      minHeight: 1280,
    );
    if (result == null) return file;
    return File(result.path);
  }
}
