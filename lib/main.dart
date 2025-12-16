import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';
import 'package:flutter_shopping_app_with_api/auth/auth.dart';
import 'package:flutter_shopping_app_with_api/constants/navigation.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:flutter_shopping_app_with_api/util/auth_manager.dart';
import 'package:flutter_shopping_app_with_api/screen/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/auth_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/home_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/category_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/checkout_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://ozcwhhhnutlvvcainutp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im96Y3doaGhudXRsdnZjYWludXRwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwODUzNTQsImV4cCI6MjA3OTY2MTM1NH0.uDpXHBRmreUh3Cz4hQrFQjApgR04InKBsQWLqcnxCEM',
  );

  // Initialize dependencies
  await getInitit();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AuthCubit()),
          BlocProvider(create: (context) => HomeCubit()),
          BlocProvider(create: (context) => CategoryCubit()),
          BlocProvider(create: (context) => CartCubit()),
          BlocProvider(create: (context) => CheckoutCubit()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
          home: const SplashWrapper(),
        ),
      ),
    );
  }
}

/// This wrapper shows the SplashScreen first,
/// then decides where to navigate.
class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  bool _isReady = false;
  bool _goHome = false;

  @override
  void initState() {
    super.initState();
    _prepareApp();
  }

  Future<void> _prepareApp() async {
    // Delay to actually show splash screen
    await Future.delayed(const Duration(seconds: 2));

    final token = AuthManager.readAuth();
    final hasUserData = AuthManager.getUserId().isNotEmpty;

    setState(() {
      _goHome = token.isNotEmpty && hasUserData;
      _isReady = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Always show splash first
    if (!_isReady) {
      return const SplashScreen(initialRoute: '/splash');
    }

    // Navigate automatically
    return _goHome ? const Navigation_Screen() : const AuthPage();
  }
}
