import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthProvider {
  final _auth = Supabase.instance.client.auth;
  Session? get session => _auth.currentSession;
  User? get user => _auth.currentUser;
  Stream<AuthState> get changes => _auth.onAuthStateChange;

  Future<AuthResponse> signUp(
    String email,
    String password,
    String fullName,
    String dept,
  ) => _auth.signUp(
    email: email,
    password: password,
    data: {'full_name': fullName, 'department': dept},
  );

  Future<AuthResponse> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();
}
