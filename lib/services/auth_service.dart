// TODO Implement this library.
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<User?> signIn({required String email, required String password}) async {
    try {
      final session = await _client.auth.signInWithPassword(email: email, password: password);
      return session.user;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception("Unexpected error: $e");
    }
  }

  Future<User?> signUp({required String email, required String password}) async {
    try {
      final session = await _client.auth.signUp(email: email, password: password);
      return session.user;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception("Unexpected error: $e");
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;
}
