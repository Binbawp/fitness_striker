import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository(this._supabase);

  // Register a new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'display_name': displayName,
      },
    );
  }

  // Login existing user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Logout current user
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // Get currently logged-in user
  User? get currentUser => _supabase.auth.currentUser;

  // Listen to authentication changes
  Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;
}
