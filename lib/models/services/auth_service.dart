import 'supabase_service.dart';
import 'session_service.dart';

class AuthService {
  final SupabaseService _supabase;
  AuthService(this._supabase);

  Future<void> register(
    String email,
    String password,
    String fullName,
    String dept,
  ) async {
    await _supabase.signUp(email, password, fullName, dept);
    await SessionService.to.load();
  }

  Future<void> login(String email, String password) async {
    await _supabase.signIn(email, password);
    await SessionService.to.load();
  }

  Future<void> logout() async {
    await _supabase.signOut();
    SessionService.to.clear();
  }

  bool get isLoggedIn => _supabase.session != null;
}