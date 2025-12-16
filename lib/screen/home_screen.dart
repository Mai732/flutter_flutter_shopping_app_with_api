import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/constants/color.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_state.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/home_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/home_state.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/model/banner.dart';
import 'package:flutter_shopping_app_with_api/util/cach_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  List<Banner_model> _allProducts = [];
  List<Banner_model> _filteredProducts = [];
  bool _isSearching = false;
  bool _initialLoadComplete = false;

  @override
  void initState() {
    super.initState();
    // Force reload products when screen is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProducts();
    });
  }

  void _loadProducts() {
    final homeCubit = context.read<HomeCubit>();
    // Reset state and load fresh data
    homeCubit.getInitializeData();
    setState(() {
      _initialLoadComplete = true;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchProducts() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      setState(() {
        _isSearching = true;
        _filteredProducts = _allProducts.where((product) {
          return product.title.toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    } else {
      setState(() {
        _isSearching = false;
        _filteredProducts = [];
      });
    }
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _isSearching = false;
      _filteredProducts = [];
    });
  }

  void _addToCart(Banner_model product, BuildContext context) {
    // Add to cart using CartCubit
    context.read<CartCubit>().addToCart(product);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
    
    print('✅ Added ${product.title} to cart');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: BlocConsumer<HomeCubit, HomeState>(
          listener: (context, state) {
            if (state is HomeRequestSuccessState) {
              state.bannerList.fold(
                (error) {
                  print('❌ Home screen error: $error');
                },
                (products) {
                  // Store products for search functionality
                  if (_allProducts.isEmpty) {
                    _allProducts = products;
                  }
                },
              );
            }
          },
          builder: (context, state) {
            // Show loading initially
            if (!_initialLoadComplete) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is HomeLoadingState) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is HomeRequestSuccessState) {
              return state.bannerList.fold(
                (error) => _buildErrorState(error),
                (products) {
                  // Update products list
                  if (_allProducts.length != products.length) {
                    _allProducts = products;
                  }

                  final displayProducts = _isSearching ? _filteredProducts : products;

                  return CustomScrollView(
                    slivers: [
                      _buildAppBar(context),
                      _buildSearchWidget(),
                      if (_isSearching) _buildSearchResultsTitle(),
                      if (_isSearching && _filteredProducts.isEmpty) _buildNoResults(),
                      if (!_isSearching) _buildFeaturedProductsSection(displayProducts),
                      if (!_isSearching) _buildBestSellingTitle(),
                      _buildBestSellingGrid(displayProducts, context),
                    ],
                  );
                },
              );
            }
            return _buildErrorState('Error loading products');
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.w, color: Colors.red),
          SizedBox(height: 16.h),
          Text(
            'An error occurred',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8.h),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: _loadProducts,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLogoContainer(),
            BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                int cartItemCount = 0;
                if (state is CartLoadedState) {
                  cartItemCount = state.cartItems.length;
                }
                
                return Stack(
                  children: [
                    _buildCartIconContainer(),
                    if (cartItemCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            cartItemCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoContainer() {
    return Container(
      width: 45.w,
      height: 40.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: Colors.white,
      ),
      child: Center(
        child: Text(
          'ZEST',
          style: TextStyle(
            fontFamily: 'Pacifico', 
            fontSize: 15.sp,
            fontWeight: FontWeight.normal,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildCartIconContainer() {
    return Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: Colors.white,
      ),
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: Icon(Icons.shopping_cart_outlined, color: Colors.black),
      ),
    );
  }

  SliverToBoxAdapter _buildSearchWidget() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Container(
                height: 50.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    SizedBox(width: 15.w),
                    Icon(Icons.search, size: 25.w),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                        ),
                        onChanged: (value) => _searchProducts(),
                      ),
                    ),
                    if (_isSearching)
                      IconButton(
                        icon: Icon(Icons.clear, size: 20.w),
                        onPressed: _clearSearch,
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: _searchProducts,
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    color: Colors.black,
                  ),
                  child: Icon(Icons.search, size: 25.w, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSearchResultsTitle() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
        child: Text(
          'Search Results (${_filteredProducts.length})',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildNoResults() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(20.h),
        child: Center(
          child: Text(
            'No products found for "${_searchController.text}"',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedProductsSection(List<Banner_model> products) {
    if (products.isEmpty) return const SliverToBoxAdapter(child: SizedBox());
    
    final featuredProducts = products.take(3).toList();
    
    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(
            height: 200.h,
            child: PageView(
              controller: _pageController,
              children: featuredProducts.map((product) => _buildFeaturedProductItem(product)).toList(),
            ),
          ),
          SizedBox(height: 10.h),
          SmoothPageIndicator(
            controller: _pageController,
            count: featuredProducts.length,
            effect: WormEffect(
              dotHeight: 11.h,
              dotWidth: 11.w,
              activeDotColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedProductItem(Banner_model product) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 5.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: CacheImage(
                imageUrl: product.thumbnail,
                banner: true,
                radius: 10,
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: EdgeInsets.all(15.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    if (product.description != null)
                      Text(
                        product.description!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildBestSellingTitle() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
        child: Text(
          _isSearching ? 'Search Results' : 'Featured Products',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBestSellingGrid(List<Banner_model> products, BuildContext context) {
    if (products.isEmpty && _isSearching) {
      return const SliverToBoxAdapter(child: SizedBox());
    }
    
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 320.h,
        mainAxisSpacing: 10.h,
        crossAxisSpacing: 10.w,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return _buildProductItem(products[index], context);
        },
        childCount: products.length,
      ),
    );
  }

  Widget _buildProductItem(Banner_model product, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade400,
            offset: const Offset(2, 2),
            blurRadius: 8.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 170.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.r),
                topRight: Radius.circular(10.r),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.r),
                topRight: Radius.circular(10.r),
              ),
              child: CacheImage(
                imageUrl: product.thumbnail,
                banner: true,
                radius: 0,
              ),
            ),
          ),
          
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 38.h,
                  child: Text(
                    product.title,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 6.h),
                
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10.h),
                
                GestureDetector(
                  onTap: () => _addToCart(product, context),
                  child: Container(
                    width: double.infinity,
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Center(
                      child: Text(
                        'Add to Cart',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}