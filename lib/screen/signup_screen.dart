
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/auth_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/auth_state.dart';
import 'package:flutter_shopping_app_with_api/screen/home_screen.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';

class SignUPScreen extends StatefulWidget {
  final VoidCallback show;
  const SignUPScreen({super.key, required this.show});

  @override
  State<SignUPScreen> createState() => _SignUPScreenState();
}

class _SignUPScreenState extends State<SignUPScreen> {
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _validationError;

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _nameFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  String? _validateForm() {
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (email.isEmpty || name.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      return 'Please fill in all fields';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters long';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }

    return null;
  }

  void _handleSignUp() {
    final validationError = _validateForm();
    if (validationError != null) {
      setState(() {
        _validationError = validationError;
      });
      _showSnackBar(context, validationError);
      return;
    }

    setState(() {
      _validationError = null;
    });

    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    print('🔄 UI: Starting signup process...');
    BlocProvider.of<AuthCubit>(context).register(
      email, 
      password, 
      confirmPassword, 
      name
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: ListView(
            children: [
              SizedBox(height: 40.h),
              _buildTitle(),
              SizedBox(height: 30.h),
              _buildNameField(),
              SizedBox(height: 15.h),
              _buildEmailField(),
              SizedBox(height: 15.h),
              _buildPasswordField(),
              SizedBox(height: 15.h),
              _buildConfirmPasswordField(),
              if (_validationError != null) ...[
                SizedBox(height: 10.h),
                _buildValidationError(),
              ],
              SizedBox(height: 8.h),
              _buildLoginPrompt(),
              SizedBox(height: 20.h),
              _buildSignUpButton(),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          'Create Account',
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Sign up to get started',
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildValidationError() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      child: Text(
        _validationError!,
        style: TextStyle(
          color: Colors.red,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: TextField(
        controller: _nameController,
        focusNode: _nameFocusNode,
        textInputAction: TextInputAction.next,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          hintText: 'Full Name',
          prefixIcon: Icon(
            Icons.person,
            color: _nameFocusNode.hasFocus ? Colors.black : Colors.grey[600],
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: Colors.black, width: 2.w),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        ),
        onSubmitted: (_) {
          FocusScope.of(context).requestFocus(_emailFocusNode);
        },
      ),
    );
  }

  Widget _buildEmailField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: TextField(
        controller: _emailController,
        focusNode: _emailFocusNode,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          hintText: 'Email Address',
          prefixIcon: Icon(
            Icons.email,
            color: _emailFocusNode.hasFocus ? Colors.black : Colors.grey[600],
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: Colors.black, width: 2.w),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        ),
        onSubmitted: (_) {
          FocusScope.of(context).requestFocus(_passwordFocusNode);
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: TextField(
        controller: _passwordController,
        focusNode: _passwordFocusNode,
        obscureText: !_isPasswordVisible,
        textInputAction: TextInputAction.next,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          hintText: 'Password',
          prefixIcon: Icon(
            Icons.key,
            color: _passwordFocusNode.hasFocus ? Colors.black : Colors.grey[600],
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
              color: _passwordFocusNode.hasFocus ? Colors.black : Colors.grey[600],
            ),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: Colors.black, width: 2.w),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        ),
        onSubmitted: (_) {
          FocusScope.of(context).requestFocus(_confirmPasswordFocusNode);
        },
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: TextField(
        controller: _confirmPasswordController,
        focusNode: _confirmPasswordFocusNode,
        obscureText: !_isConfirmPasswordVisible,
        textInputAction: TextInputAction.done,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          hintText: 'Confirm Password',
          prefixIcon: Icon(
            Icons.key,
            color: _confirmPasswordFocusNode.hasFocus ? Colors.black : Colors.grey[600],
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
              color: _confirmPasswordFocusNode.hasFocus ? Colors.black : Colors.grey[600],
            ),
            onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: Colors.black, width: 2.w),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        ),
        onSubmitted: (_) {
          _handleSignUp();
        },
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          "Already have an account?  ",
          style: TextStyle(color: Colors.grey[700], fontSize: 14.sp),
        ),
        GestureDetector(
          onTap: widget.show,
          child: Text(
            "Login",
            style: TextStyle(
              color: Colors.blue,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpButton() {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthRequestSuccessState) {
          state.response.fold(
            (error) {
              print('❌ UI: Signup failed with error: $error');
              _showSnackBar(context, error);
            },
            (success) {
              print('✅ UI: Signup successful, navigating to home');
              print('💾 Cached user info: ${AuthManager.getUserName()}, ${AuthManager.getUserEmail()}');
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
          );
        }
      },
      builder: (context, state) {
        if (state is AuthLoadingState) {
          return Container(
            height: 50.h,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          );
        }

        return GestureDetector(
          onTap: _handleSignUp,
          child: Container(
            height: 50.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Center(
              child: Text(
                'Sign Up',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}