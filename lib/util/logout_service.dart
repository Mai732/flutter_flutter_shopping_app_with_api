
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_manager.dart';

class LogoutService {
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final SupabaseClient _supabase = Supabase.instance.client;

  static Future<void> logout() async {
    try {
      print('🚪 Starting logout process...');
      
      // Clear Firebase auth
      await _firebaseAuth.signOut();
      
      // Clear Supabase auth
      await _supabase.auth.signOut();
      
      // Clear cached data
      AuthManager.logout();
      
      print('✅ Logout successful');
    } catch (e) {
      print('❌ Error during logout: $e');
      throw Exception('Logout failed: $e');
    }
  }
}