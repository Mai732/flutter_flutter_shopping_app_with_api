
import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/auth_state.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';
import 'package:flutter_shopping_app_with_api/util/supabase_service.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthCubit() : super(AuthInitState());

  Future<void> login(String email, String password) async {
    emit(AuthLoadingState());
    try {
      print('🔐 Attempting Firebase login for: $email');
      
      final UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print('✅ Firebase login successful: ${userCredential.user!.uid}');
        
        // Get the Firebase ID token
        final token = await userCredential.user!.getIdToken();
        AuthManager.saveToken(token!);
        
        // Save user info to cache for profile screen
        AuthManager.saveUserInfo(
          userCredential.user!.uid,
          userCredential.user!.email ?? '',
          userName: userCredential.user!.displayName ?? 'User',
          profileImage: userCredential.user!.photoURL ?? ''
        );
        
        // SYNC USER TO SUPABASE (with error handling)
        try {
          await SupabaseService.syncFirebaseUserToSupabase(
            firebaseUid: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            name: userCredential.user!.displayName ?? 'User',
          );
        } catch (e) {
          print('⚠️ Supabase sync failed but continuing: $e');
        }
        
        emit(AuthRequestSuccessState(const Right('Login successful')));
      } else {
        emit(AuthRequestSuccessState(const Left('Login failed - no user returned')));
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
      
      emit(AuthRequestSuccessState(Left(errorMessage)));
    } catch (e) {
      print('❌ Unknown login error: $e');
      emit(AuthRequestSuccessState(Left('An unexpected error occurred')));
    }
  }

  Future<void> register(String email, String password, String confirmPassword, String name) async {
    emit(AuthLoadingState());
    try {
      print('📝 Attempting Firebase registration for: $email, $name');
      
      // Validate passwords match
      if (password != confirmPassword) {
        emit(AuthRequestSuccessState(const Left('Passwords do not match')));
        return;
      }

      // Validate password strength
      if (password.length < 6) {
        emit(AuthRequestSuccessState(const Left('Password must be at least 6 characters long')));
        return;
      }

      final UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print('✅ Firebase registration successful: ${userCredential.user!.uid}');
        
        // Update user profile with display name
        await userCredential.user!.updateDisplayName(name);
        
        // Get the Firebase ID token
        final token = await userCredential.user!.getIdToken();
        AuthManager.saveToken(token!);
        
        // Save user info to cache for profile screen
        AuthManager.saveUserInfo(
          userCredential.user!.uid,
          userCredential.user!.email ?? '',
          userName: name,
          profileImage: userCredential.user!.photoURL ?? ''
        );
        
        // SYNC USER TO SUPABASE (with error handling)
        try {
          await SupabaseService.syncFirebaseUserToSupabase(
            firebaseUid: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            name: name,
          );
        } catch (e) {
          print('⚠️ Supabase sync failed but continuing: $e');
        }
        
        emit(AuthRequestSuccessState(const Right('Registration successful')));
      } else {
        emit(AuthRequestSuccessState(const Left('Registration failed - no user returned')));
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
      
      emit(AuthRequestSuccessState(Left(errorMessage)));
    } catch (e) {
      print('❌ Unknown registration error: $e');
      emit(AuthRequestSuccessState(Left('An unexpected error occurred')));
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      AuthManager.logout();
      print('✅ AuthCubit: User logged out successfully');
    } catch (e) {
      print('❌ AuthCubit: Logout error: $e');
    }
  }

  User? get currentUser => _firebaseAuth.currentUser;
}