
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CachedUserManager {
  static final SharedPreferences _sharedPreferences = locator.get();

  static const String _userIdKey = 'cached_user_id';
  static const String _userEmailKey = 'cached_user_email';
  static const String _userNameKey = 'cached_user_name';
  static const String _userProfileImageKey = 'cached_profile_image';

  // Save user info to cache
  static void saveUserInfo(String userId, String userEmail, {String? userName, String? profileImage}) {
    _sharedPreferences.setString(_userIdKey, userId);
    _sharedPreferences.setString(_userEmailKey, userEmail);
    if (userName != null) {
      _sharedPreferences.setString(_userNameKey, userName);
    }
    if (profileImage != null) {
      _sharedPreferences.setString(_userProfileImageKey, profileImage);
    }
    print('💾 User info cached - ID: $userId, Email: $userEmail, Name: $userName');
  }

  // Get user info from cache
  static String getUserId() {
    return _sharedPreferences.getString(_userIdKey) ?? '';
  }

  static String getUserEmail() {
    return _sharedPreferences.getString(_userEmailKey) ?? '';
  }

  static String getUserName() {
    return _sharedPreferences.getString(_userNameKey) ?? 'User';
  }

  static String getProfileImage() {
    return _sharedPreferences.getString(_userProfileImageKey) ?? '';
  }

  // Save profile image separately
  static void saveProfileImage(String imageUrl) {
    _sharedPreferences.setString(_userProfileImageKey, imageUrl);
    print('🖼️ Profile image cached: $imageUrl');
  }

  // Update user name
  static void updateUserName(String userName) {
    _sharedPreferences.setString(_userNameKey, userName);
    print('✏️ User name updated in cache: $userName');
  }

  // Clear all user cache
  static void clearUserCache() {
    _sharedPreferences.remove(_userIdKey);
    _sharedPreferences.remove(_userEmailKey);
    _sharedPreferences.remove(_userNameKey);
    _sharedPreferences.remove(_userProfileImageKey);
    print('🗑️ User cache cleared');
  }

  // Check if user is cached
  static bool get isUserCached {
    return _sharedPreferences.getString(_userIdKey)?.isNotEmpty ?? false;
  }

  // Get all user data as map
  static Map<String, String> getUserData() {
    return {
      'id': getUserId(),
      'email': getUserEmail(),
      'name': getUserName(),
      'profileImage': getProfileImage(),
    };
  }
}