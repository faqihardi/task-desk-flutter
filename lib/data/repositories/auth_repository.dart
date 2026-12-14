import '../providers/supabase_auth_provider.dart';
import '../../core/services/app_session.dart';

class AuthRepository {
  final SupabaseAuthProvider _auth;
  AuthRepository(this._auth);

  Future<void> register(
    String email,
    String password,
    String fullName,
    String dept,
  ) async {
    await _auth.signUp(email, password, fullName, dept);
    await AppSession.to.load();
  }

  Future<void> login(String email, String password) async {
    await _auth.signIn(email, password);
    await AppSession.to.load();
  }

  Future<void> logout() async {
    await _auth.signOut();
    AppSession.to.clear();
  }

  bool get isLoggedIn => _auth.session != null;
}
