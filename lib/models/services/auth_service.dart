import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'session_service.dart';
import 'supabase_service.dart';

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final SupabaseService _supabase;
  AuthService(this._supabase);

  Future<void> register(
    String email,
    String password,
    String fullName,
    String dept,
  ) async {
    try {
      await _supabase.signUp(email, password, fullName, dept);
      debugPrint('register: signUp selesai');
      await SessionService.to.load();
      debugPrint('register: load selesai');
    } on AuthException catch (e) {
      throw _mapAuthError(e);
    } on PostgrestException catch (e) {
      debugPrint('register: PostgrestException ${e.message} (${e.code})');
      throw const AuthFailure(
        'Gagal menyimpan profil. Pastikan skema SQL & trigger sudah dijalankan di Supabase.',
      );
    } catch (e) {
      debugPrint('register: $e');
      throw const AuthFailure('Registrasi gagal. Coba lagi.');
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _supabase.signIn(email, password);
      await SessionService.to.load();
    } on AuthException catch (e) {
      throw _mapAuthError(e);
    } on PostgrestException catch (e) {
      debugPrint('login: PostgrestException ${e.message} (${e.code})');
      throw const AuthFailure(
        'Profil belum tersedia. Pastikan skema SQL & trigger sudah dijalankan di Supabase.',
      );
    } catch (e) {
      debugPrint('login: $e');
      throw const AuthFailure('Login gagal. Coba lagi.');
    }
  }

  Future<void> logout() async {
    await _supabase.signOut();
    SessionService.to.clear();
  }

  bool get isLoggedIn => _supabase.session != null;

  AuthFailure _mapAuthError(AuthException e) {
    debugPrint('auth: ${e.toString()}');
    final code = e.code ?? '';
    final msg = e.message;
    switch (code) {
      case 'user_already_exists':
        return const AuthFailure('Email sudah terdaftar. Silakan login.');
      case 'email_not_confirmed':
        return const AuthFailure(
          'Email belum dikonfirmasi. Cek inbox email Anda.',
        );
      case 'invalid_credentials':
        return const AuthFailure('Email atau password salah.');
      case 'weak_password':
        return const AuthFailure(
          'Password terlalu lemah. Gunakan minimal 6 karakter.',
        );
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return const AuthFailure(
          'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.',
        );
    }
    // Fallback untuk kode yang tidak distandarisasi server.
    if (msg.contains('already registered')) {
      return const AuthFailure('Email sudah terdaftar. Silakan login.');
    }
    if (msg.contains('not confirmed')) {
      return const AuthFailure(
        'Email belum dikonfirmasi. Cek inbox email Anda.',
      );
    }
    if (msg.contains('Invalid login credentials')) {
      return const AuthFailure('Email atau password salah.');
    }
    if (msg.contains('saving new user') || msg.contains('database')) {
      return const AuthFailure(
        'Gagal menyimpan profil. Pastikan skema SQL & trigger sudah dijalankan di Supabase.',
      );
    }
    if (msg.contains('rate limit')) {
      return const AuthFailure(
        'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.',
      );
    }
    return const AuthFailure('Autentikasi gagal. Coba lagi.');
  }
}
