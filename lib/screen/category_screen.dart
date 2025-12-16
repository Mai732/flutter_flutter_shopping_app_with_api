
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/constants/color.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/category_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/category_state.dart';
import 'package:flutter_shopping_app_with_api/util/cach_image.dart';
import 'package:flutter_shopping_app_with_api/screen/category_products_screen.dart'; 
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _allCategories = [];
  List<Map<String, dynamic>> _filteredCategories = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Load categories when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryCubit>().getCategories();
    });
  }

  void _searchCategories(String query) {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _filteredCategories = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _filteredCategories = _allCategories.where((category) {
        final categoryName = category['name']?.toString().toLowerCase() ?? '';
        return categoryName.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _isSearching = false;
      _filteredCategories = [];
    });
  }

  void _onCategoryTap(Map<String, dynamic> category) {
    // Navigate to category products screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryProductsScreen(
          categoryId: category['id'],
          categoryName: category['name'],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: BlocBuilder<CategoryCubit, CategoryState>(
          builder: (context, state) {
            if (state is CategoryLoadingState) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is CategorySuccessState) {
              // Store categories for search functionality
              if (_allCategories.isEmpty) {
                _allCategories = state.categories;
              }

              final displayCategories = _isSearching ? _filteredCategories : state.categories;

              return CustomScrollView(
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
                      child: Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.r),
                          color: Colors.white,
                        ),
                        child: Row(
                          children: [
                            SizedBox(width: 15.w),
                            Icon(Icons.search, size: 25.w, color: Colors.grey),
                            SizedBox(width: 15.w),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Search categories...',
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(color: Colors.grey.shade500),
                                ),
                                onChanged: _searchCategories,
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
                  ),

                  // Search Results Header
                  if (_isSearching) 
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                        child: Text(
                          'Search Results (${_filteredCategories.length})',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),

                  // No Search Results
                  if (_isSearching && _filteredCategories.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20.h),
                        child: Center(
                          child: Text(
                            'No categories found for "${_searchController.text}"',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // No Categories Available
                  if (displayCategories.isEmpty && !_isSearching)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20.h),
                        child: Center(
                          child: Text(
                            'No categories available',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    )

                  // Categories Grid
                  else if (displayCategories.isNotEmpty)
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 200.h,
                          mainAxisSpacing: 15.h,
                          crossAxisSpacing: 15.w,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final category = displayCategories[index];
                            return _buildCategoryItem(category);
                          },
                          childCount: displayCategories.length,
                        ),
                      ),
                    ),
                ],
              );
            } else if (state is CategoryErrorState) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.h),
                  child: Text(
                    state.errorMessage,
                    style: TextStyle(fontSize: 16.sp),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return const Center(child: Text('Loading categories...'));
          },
        ),
      ),
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    return GestureDetector(
      onTap: () => _onCategoryTap(category),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Category Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.r),
                    topRight: Radius.circular(15.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.r),
                    topRight: Radius.circular(15.r),
                  ),
                  child: CacheImage(
                    imageUrl: category['image'],
                    banner: true,
                    radius: 0,
                  ),
                ),
              ),
            ),
            
            // Category Name
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15.r),
                    bottomRight: Radius.circular(15.r),
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Text(
                      category['name'],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}