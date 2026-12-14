import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';

/// Gabungan eks-SupabaseAuthProvider, SupabaseDbProvider, SupabaseStorageProvider.
class SupabaseService {
  SupabaseClient get client => Supabase.instance.client;

  // -- Auth shortcuts --
  Session? get session => Supabase.instance.client.auth.currentSession;
  User? get user => Supabase.instance.client.auth.currentUser;
  Stream<AuthState> get authChanges =>
      Supabase.instance.client.auth.onAuthStateChange;

  Future<AuthResponse> signUp(
    String email,
    String password,
    String fullName,
    String dept,
  ) =>
      Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'department': dept},
      );

  Future<AuthResponse> signIn(String email, String password) =>
      Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

  Future<void> signOut() => Supabase.instance.client.auth.signOut();

  // -- Storage shortcut --
  Future<String> uploadAttachment({
    required String uid,
    required String ticketId,
    required Uint8List bytes,
  }) async {
    final path = '$uid/$ticketId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await Supabase.instance.client.storage
        .from(AppConstants.bucketAttachments)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return Supabase.instance.client.storage
        .from(AppConstants.bucketAttachments)
        .getPublicUrl(path);
  }
}