import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';

class SupabaseStorageProvider {
  final _storage = Supabase.instance.client.storage;

  /// Path konvensi: {uid}/{ticketId}/{ts}.jpg  (sesuai policy RLS storage)
  Future<String> uploadAttachment({
    required String uid,
    required String ticketId,
    required Uint8List bytes,
  }) async {
    final path = '$uid/$ticketId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _storage
        .from(AppConstants.bucketAttachments)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return _storage.from(AppConstants.bucketAttachments).getPublicUrl(path);
  }
}
