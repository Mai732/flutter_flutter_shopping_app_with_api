import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';
import 'package:flutter_shopping_app_with_api/util/exception.dart';

abstract class IAuthenticationDatasource {
  Future<void> register(
      String email, String password, String confirmPassword, String name);
  Future<String> login(String email, String password);
}

class AuthenticationRemote extends IAuthenticationDatasource {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  Future<String> login(String email, String password) async {
    try {
      print('🔐 Datasource: Attempting Firebase login for: $email');
      
      final UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print('✅ Firebase login successful: ${userCredential.user!.uid}');
        
        final token = await userCredential.user!.getIdToken();
        AuthManager.saveToken(token!);
        AuthManager.saveUserInfo(userCredential.user!.uid, userCredential.user!.email ?? '');
        
        return token;
      } else {
        throw ApiException('Login failed - no user returned');
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase login error: ${e.code} - ${e.message}');
      String errorMessage = 'Login failed';
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      
      throw ApiException(errorMessage);
    } catch (e) {
      print('❌ Unknown login error: $e');
      throw ApiException('An unexpected error occurred');
    }
  }

  @override
  Future<void> register(String email, String password, String confirmPassword, String name) async {
    try {
      print('📝 Datasource: Attempting Firebase registration for: $email, $name');
      
      if (password != confirmPassword) {
        throw ApiException('Passwords do not match');
      }

      if (password.length < 6) {
        throw ApiException('Password must be at least 6 characters long');
      }

      final UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print('✅ Firebase registration successful: ${userCredential.user!.uid}');
        
        await userCredential.user!.updateDisplayName(name);
        
        final token = await userCredential.user!.getIdToken();
        AuthManager.saveToken(token!);
        AuthManager.saveUserInfo(userCredential.user!.uid, userCredential.user!.email ?? '');
      } else {
        throw ApiException('Registration failed - no user returned');
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase registration error: ${e.code} - ${e.message}');
      String errorMessage = 'Registration failed';
      
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'An account already exists with this email';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak';
          break;
        default:
          errorMessage = 'Registration failed: ${e.message}';
      }
      
      throw ApiException(errorMessage);
    } catch (e) {
      print('❌ Unknown registration error: $e');
      throw ApiException('An unexpected error occurred');
    }
  }
}