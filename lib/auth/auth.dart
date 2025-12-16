
import 'package:flutter/material.dart';
import 'package:flutter_shopping_app_with_api/screen/login_screen.dart';
import 'package:flutter_shopping_app_with_api/screen/signup_screen.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  
  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Remove BlocProvider since it's now provided globally in main.dart
    return _isLogin 
        ? LoginScreen(show: _toggleAuthMode)
        : SignUPScreen(show: _toggleAuthMode);
  }
}