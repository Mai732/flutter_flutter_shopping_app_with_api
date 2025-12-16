
import 'package:flutter/material.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cached_user_manager.dart';

class AuthManager {
  static final ValueNotifier<String?> authChangeNotifier = ValueNotifier(null);
  static final SharedPreferences _sharedPreferences = locator.get();

  static const String _tokenKey = 'firebase_token';

  static void saveToken(String token) {
    _sharedPreferences.setString(_tokenKey, token);
    authChangeNotifier.value = token;
    print('🔐 Auth token saved');
  }

  static String readAuth() {
    return _sharedPreferences.getString(_tokenKey) ?? '';
  }

  static void saveUserInfo(String userId, String userEmail, {String? userName, String? profileImage}) {
    CachedUserManager.saveUserInfo(userId, userEmail, userName: userName, profileImage: profileImage);
  }

  static String getUserId() {
    return CachedUserManager.getUserId();
  }

  static String getUserEmail() {
    return CachedUserManager.getUserEmail();
  }

  static String getUserName() {
    return CachedUserManager.getUserName();
  }

  static void saveProfileImage(String imageUrl) {
    CachedUserManager.saveProfileImage(imageUrl);
  }

  static String getProfileImage() {
    return CachedUserManager.getProfileImage();
  }

  static void logout() {
    _sharedPreferences.remove(_tokenKey);
    CachedUserManager.clearUserCache();
    authChangeNotifier.value = null;
    print('🚪 User logged out and cache cleared');
  }

  static bool get isLoggedIn {
    return readAuth().isNotEmpty && CachedUserManager.isUserCached;
  }
}