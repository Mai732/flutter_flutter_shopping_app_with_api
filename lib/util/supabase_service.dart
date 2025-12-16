
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';

class SupabaseService {
  static final SupabaseClient _supabase = locator.get();

  // Sync Firebase user to Supabase
  static Future<void> syncFirebaseUserToSupabase({
    required String firebaseUid,
    required String email,
    required String name,
  }) async {
    try {
      print('🔄 Syncing Firebase user to Supabase: $email');
      
      // First check if user already exists
      final existingUser = await _getUserProfile(firebaseUid);
      
      if (existingUser == null) {
        // Insert new user
        final response = await _supabase
            .from('users')
            .insert({
              'firebase_uid': firebaseUid,
              'email': email,
              'name': name,
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            })
            .select();
        
        print('✅ New user created in Supabase: $response');
      } else {
        // Update existing user
        final response = await _supabase
            .from('users')
            .update({
              'email': email,
              'name': name,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('firebase_uid', firebaseUid)
            .select();
        
        print('✅ Existing user updated in Supabase: $response');
      }
    } catch (e) {
      print('❌ Error syncing user to Supabase: $e');
      // Don't throw error - we want to continue even if Supabase sync fails
    }
  }

  // Upload profile image to Supabase storage
  static Future<String?> uploadProfileImage({
    required String firebaseUid,
    required File imageFile,
  }) async {
    try {
      print('🔄 Uploading profile image for user: $firebaseUid');
      
      // Generate unique file name
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storagePath = '$firebaseUid/$fileName';
      
      print('📁 Storage path: $storagePath');
      
      // Upload image to Supabase storage
      final uploadResult = await _supabase.storage
          .from('profile-images')
          .upload(storagePath, imageFile);
      
      print('✅ Image uploaded to Supabase storage: $uploadResult');
      
      // Get public URL
      final publicUrl = _supabase.storage
          .from('profile-images')
          .getPublicUrl(storagePath);
      
      print('📸 Profile image URL: $publicUrl');
      
      // Update user profile with image URL
      await _updateUserProfileImage(firebaseUid, publicUrl);
      
      print('✅ User profile updated with image URL');
      
      return publicUrl;
    } catch (e) {
      print('❌ Error uploading profile image to Supabase: $e');
      return null;
    }
  }

  // Helper method to update user profile image
  static Future<void> _updateUserProfileImage(String firebaseUid, String imageUrl) async {
    try {
      final response = await _supabase
          .from('users')
          .update({
            'profile_image_url': imageUrl,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('firebase_uid', firebaseUid);
      
      print('✅ User image URL updated in database');
    } catch (e) {
      print('❌ Error updating user image URL: $e');
      // Try to create user if they don't exist
      await _createUserIfNotExists(firebaseUid, imageUrl);
    }
  }

  // Helper method to create user if they don't exist
  static Future<void> _createUserIfNotExists(String firebaseUid, String imageUrl) async {
    try {
      final response = await _supabase
          .from('users')
          .insert({
            'firebase_uid': firebaseUid,
            'email': 'user_$firebaseUid@example.com', // placeholder email
            'name': 'User',
            'profile_image_url': imageUrl,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .select();
      
      print('✅ Created new user with image URL: $response');
    } catch (e) {
      print('❌ Error creating new user: $e');
    }
  }

  // Get user profile from Supabase
  static Future<Map<String, dynamic>?> getUserProfile(String firebaseUid) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('firebase_uid', firebaseUid)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('❌ Error getting user profile from Supabase: $e');
      return null;
    }
  }

  // Helper method to get user profile (internal use)
  static Future<Map<String, dynamic>?> _getUserProfile(String firebaseUid) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('firebase_uid', firebaseUid)
          .maybeSingle();
      
      return response;
    } catch (e) {
      return null;
    }
  }

  // Update user profile in Supabase
  static Future<void> updateUserProfile({
    required String firebaseUid,
    required String name,
    String? profileImageUrl,
  }) async {
    try {
      final updateData = {
        'name': name,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (profileImageUrl != null) {
        updateData['profile_image_url'] = profileImageUrl;
      }
      
      final response = await _supabase
          .from('users')
          .update(updateData)
          .eq('firebase_uid', firebaseUid);
      
      print('✅ User profile updated in Supabase');
    } catch (e) {
      print('❌ Error updating user profile in Supabase: $e');
      // Create user if they don't exist
      await _createBasicUser(firebaseUid, name, profileImageUrl);
    }
  }

  // Helper method to create basic user
  static Future<void> _createBasicUser(String firebaseUid, String name, String? profileImageUrl) async {
    try {
      final userData = {
        'firebase_uid': firebaseUid,
        'email': 'user_$firebaseUid@example.com',
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (profileImageUrl != null) {
        userData['profile_image_url'] = profileImageUrl;
      }
      
      await _supabase
          .from('users')
          .insert(userData)
          .select();
      
      print('✅ Created basic user profile');
    } catch (e) {
      print('❌ Error creating basic user: $e');
    }
  }
}