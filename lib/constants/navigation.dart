import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/home_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_cubit.dart';
import 'package:flutter_shopping_app_with_api/screen/category_screen.dart';
import 'package:flutter_shopping_app_with_api/screen/home_screen.dart';
import 'package:flutter_shopping_app_with_api/screen/profileScreen.dart';
import 'package:flutter_shopping_app_with_api/screen/shopping_Screen.dart';

class Navigation_Screen extends StatefulWidget {
  const Navigation_Screen({super.key});

  @override
  State<Navigation_Screen> createState() => _Navigation_ScreenState();
}

class _Navigation_ScreenState extends State<Navigation_Screen> with RestorationMixin {
  final RestorableInt _currentIndex = RestorableInt(0);
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoryScreen(),
    const ShoppingCartScreen(),
    const ProfileScreen(),
  ];

  @override
  String get restorationId => 'navigation_screen';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_currentIndex, 'current_index');
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // Use addPostFrameCallback to ensure widgets are built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        // Initialize home data
        final homeCubit = context.read<HomeCubit>();
        homeCubit.getInitializeData();
        
        // Load cart data
        final cartCubit = context.read<CartCubit>();
        cartCubit.loadCart();
        
        print('✅ Navigation screen initialized successfully');
      } catch (e) {
        print('❌ Error initializing navigation screen: $e');
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure data is loaded when dependencies change
    _initializeData();
  }

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent back button from closing app
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => setState(() => _currentIndex.value = 2),
          backgroundColor: Colors.black,
          child: const Icon(Icons.shopping_cart_outlined),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 6.w,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, 0),
                _buildNavItem(Icons.category, 1),
                SizedBox(width: 8.w), // Space for FAB
                _buildNavItem(Icons.person, 3),
              ],
            ),
          ),
        ),
        body: IndexedStack(
          index: _currentIndex.value,
          children: _screens,
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    return IconButton(
      onPressed: () {
        setState(() {
          _currentIndex.value = index;
        });
        // Force reload when switching to home screen
        if (index == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            try {
              context.read<HomeCubit>().getInitializeData();
            } catch (e) {
              print('❌ Error reloading home data: $e');
            }
          });
        }
      },
      icon: Icon(
        icon,
        size: 27.w,
        color: _currentIndex.value == index ? Colors.black : Colors.grey,
      ),
    );
  }
}