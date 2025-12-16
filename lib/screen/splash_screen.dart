import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/auth/auth.dart';
import 'package:flutter_shopping_app_with_api/constants/navigation.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';

class SplashScreen extends StatefulWidget {
  final String initialRoute;
  
  const SplashScreen({super.key, required this.initialRoute});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() {
    Future.delayed(const Duration(seconds: 3), () { 
      _checkAuthenticationAndNavigate();
    });
  }

  void _checkAuthenticationAndNavigate() {
    final token = AuthManager.readAuth();
    final hasUserData = AuthManager.getUserId().isNotEmpty;
    
    print('🔐 Splash Screen Check - Token: ${token.isNotEmpty}, UserData: $hasUserData');
    
    if (token.isNotEmpty && hasUserData) {
      // User is logged in, go to main app
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const Navigation_Screen()),
      );
    } else {
      // User is not logged in, go to auth
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          
            Image.asset(
              'assets/img.png', 
              width: 250.w,  
              height: 250.h, 
              fit: BoxFit.contain,
            ),
            SizedBox(height: 30.h), 
            const CircularProgressIndicator(),
            SizedBox(height: 30.h), 
            Text(
              'Loading...',
              style: TextStyle(
                fontSize: 18.sp, 
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'Just a moment',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}