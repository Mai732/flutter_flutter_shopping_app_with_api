import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_shopping_app_with_api/constants/color.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';
import 'package:flutter_shopping_app_with_api/auth/auth.dart';
import 'package:flutter_shopping_app_with_api/util/logout_service.dart';
import 'package:flutter_shopping_app_with_api/util/supabase_service.dart';
import 'package:flutter_shopping_app_with_api/constants/navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  
  String _profileImageUrl = '';
  bool _isLoading = false;
  bool _isPickingImage = false;
  String _userName = '';
  String _userEmail = '';
  String _userId = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCachedUserData();
    _loadUserProfileFromSupabase();
  }

  void _loadCachedUserData() {
    setState(() {
      _userName = AuthManager.getUserName();
      _userEmail = AuthManager.getUserEmail();
      _profileImageUrl = AuthManager.getProfileImage();
      _userId = AuthManager.getUserId() ?? '';
      
      _nameController.text = _userName;
      _emailController.text = _userEmail;
    });
    print('📱 Loaded cached user data - ID: $_userId, Name: $_userName, Email: $_userEmail');
  }

  Future<void> _loadUserProfileFromSupabase() async {
    if (_userId.isEmpty) return;
    
    try {
      final profile = await SupabaseService.getUserProfile(_userId);
      if (profile != null && profile['profile_image_url'] != null) {
        setState(() {
          _profileImageUrl = profile['profile_image_url'];
        });
        AuthManager.saveProfileImage(_profileImageUrl);
        print('📸 Loaded profile image from Supabase: $_profileImageUrl');
      }
    } catch (e) {
      print('❌ Error loading profile from Supabase: $e');
    }
  }

  Future<void> _pickImageFromGallery() async {
    if (_isPickingImage) {
      print('🔄 Image picker is already active, skipping...');
      return;
    }

    try {
      setState(() {
        _isPickingImage = true;
      });
      
      final cachedUserId = AuthManager.getUserId();
      if (cachedUserId == null || cachedUserId.isEmpty) {
        _showSnackBar('Please login to upload profile picture');
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        await _uploadProfileImageToSupabase(File(image.path));
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      if (mounted) {
        _showSnackBar('Failed to pick image');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  Future<void> _uploadProfileImageToSupabase(File imageFile) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final cachedUserId = AuthManager.getUserId();
      if (cachedUserId == null || cachedUserId.isEmpty) {
        _showSnackBar('Please login to upload profile picture');
        return;
      }

      // Upload to Supabase storage
      final imageUrl = await SupabaseService.uploadProfileImage(
        firebaseUid: cachedUserId,
        imageFile: imageFile,
      );

      if (imageUrl != null) {
        setState(() {
          _profileImageUrl = imageUrl;
        });

        // Update local cache
        AuthManager.saveProfileImage(_profileImageUrl);
        
        _showSnackBar('Profile picture updated successfully!');
        print('✅ Profile picture uploaded to Supabase: $imageUrl');
      } else {
        _showSnackBar('Failed to upload profile picture');
      }
    } catch (e) {
      print('❌ Error uploading image to Supabase: $e');
      _showSnackBar('Failed to update profile picture');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.isEmpty) {
      _showSnackBar('Please enter your name');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final cachedUserId = AuthManager.getUserId();
      
      if (cachedUserId != null && cachedUserId.isNotEmpty) {
        // Update in Supabase
        await SupabaseService.updateUserProfile(
          firebaseUid: cachedUserId,
          name: _nameController.text,
          profileImageUrl: _profileImageUrl,
        );

        // Update cached user name
        setState(() {
          _userName = _nameController.text;
        });

        AuthManager.saveUserInfo(
          cachedUserId, 
          _userEmail, 
          userName: _userName,
          profileImage: _profileImageUrl
        );
        
        _showSnackBar('Profile updated successfully!');
        print('✅ Profile updated for user: $cachedUserId');
      } else {
        _showSnackBar('Please login to update profile');
      }
    } catch (e) {
      print('❌ Error updating profile: $e');
      _showSnackBar('Failed to update profile');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _isUserAuthenticated() {
    final cachedUserId = AuthManager.getUserId();
    return cachedUserId != null && cachedUserId.isNotEmpty;
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _performLogout() async {
    try {
      await LogoutService.logout();
      
      print('✅ Logout successful, navigating to sign-in screen');
      
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthPage()),
        (route) => false,
      );
      
    } catch (e) {
      print('❌ Error during logout: $e');
      _showSnackBar('Logout failed. Please try again.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = _isUserAuthenticated();
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 30.h),
              _buildProfilePictureSection(isAuthenticated),
              SizedBox(height: 30.h),
              if (isAuthenticated) ...[
                _buildProfileInfoForm(),
                SizedBox(height: 40.h),
                _buildLogoutButton(),
              ] else ...[
                _buildLoginPrompt(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => _navigateToHomeScreen(context),
        ),
        SizedBox(width: 10.w),
        Text(
          'Profile',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  void _navigateToHomeScreen(BuildContext context) {
    // FIXED: Navigate to Navigation_Screen instead of HomeScreen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Navigation_Screen()),
      (route) => false,
    );
  }

  Widget _buildProfilePictureSection(bool isAuthenticated) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 3.w),
              ),
              child: (_isLoading || _isPickingImage)
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : ClipOval(
                      child: _profileImageUrl.isNotEmpty
                          ? _profileImageUrl.startsWith('http')
                              ? Image.network(
                                  _profileImageUrl,
                                  fit: BoxFit.cover,
                                  width: 120.w,
                                  height: 120.h,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildDefaultAvatar();
                                  },
                                )
                              : Image.file(
                                  File(_profileImageUrl),
                                  fit: BoxFit.cover,
                                  width: 120.w,
                                  height: 120.h,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildDefaultAvatar();
                                  },
                                )
                          : _buildDefaultAvatar(),
                    ),
            ),
            if (isAuthenticated)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                  border: Border.all(color: Colors.white, width: 3.w),
                ),
                child: IconButton(
                  icon: Icon(Icons.camera_alt, size: 18.w, color: Colors.white),
                  onPressed: (_isLoading || _isPickingImage) ? null : _pickImageFromGallery,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 15.h),
        Text(
          _userName.isNotEmpty ? _userName : 'Guest User',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          _userEmail.isNotEmpty ? _userEmail : 'Not logged in',
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey.shade600,
          ),
        ),
        if (!isAuthenticated) ...[
          SizedBox(height: 10.h),
          Text(
            'Please login to access all features',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.orange,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 120.w,
      height: 120.h,
      color: Colors.grey.shade200,
      child: Icon(
        Icons.person,
        size: 50.w,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _buildProfileInfoForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile Information',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 20.h),
        _buildTextField(
          controller: _nameController,
          label: 'Full Name',
          icon: Icons.person,
          hintText: 'Enter your full name',
        ),
        SizedBox(height: 15.h),
        _buildTextField(
          controller: _emailController,
          label: 'Email Address',
          icon: Icons.email,
          hintText: 'Enter your email',
          enabled: false,
        ),
        SizedBox(height: 25.h),
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _updateProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Update Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginPrompt() {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Column(
            children: [
              Icon(Icons.warning_amber, size: 40.w, color: Colors.orange),
              SizedBox(height: 10.h),
              Text(
                'Authentication Required',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'Please login to update your profile picture and information',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.orange.shade700,
                ),
              ),
              SizedBox(height: 15.h),
              SizedBox(
                width: double.infinity,
                height: 45.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthPage()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Text(
                    'Go to Login',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hintText,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: enabled ? Colors.white : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 5.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: Colors.grey.shade600),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: enabled ? Colors.white : Colors.grey.shade100,
              contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: OutlinedButton(
        onPressed: _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: BorderSide(color: Colors.red),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        child: Text(
          'Logout',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}