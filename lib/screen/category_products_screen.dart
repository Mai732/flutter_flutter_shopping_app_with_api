
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/constants/color.dart';
import 'package:flutter_shopping_app_with_api/data/model/banner.dart';
import 'package:flutter_shopping_app_with_api/util/cach_image.dart';
import 'package:flutter_shopping_app_with_api/util/auth_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_shopping_app_with_api/screen/checkout_screen.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final Dio _dio = Dio();
  List<Banner_model> _products = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCategoryProducts();
  }

  Future<void> _loadCategoryProducts() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      print('🌐 Loading products for category: ${widget.categoryId}');
      
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.products}',
        queryParameters: {
          'categoryId': widget.categoryId,
          'offset': '0',
          'limit': '50',
        },
        options: Options(
          headers: ApiConfig.headers,
        ),
      );

      print('🌐 Category products response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        List<Banner_model> products = [];
        
        if (data is List) {
          products = data.map<Banner_model>((product) {
            return Banner_model.fromNewApiJson(product);
          }).toList();
        }
        
        setState(() {
          _products = products;
        });
        
        print('✅ Retrieved ${_products.length} products for category ${widget.categoryName}');
      } else {
        setState(() {
          _errorMessage = 'Failed to load products: ${response.statusCode}';
        });
      }
    } catch (ex) {
      print('❌ Error fetching category products: $ex');
      setState(() {
        _errorMessage = 'Failed to load products: ${ex.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _checkoutFromCategory(BuildContext context, Banner_model product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          totalAmount: product.price,
          itemCount: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.categoryName,
          style: TextStyle(
            color: Colors.black,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.h),
                    child: Text(
                      _errorMessage,
                      style: TextStyle(fontSize: 16.sp),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 80.w,
                            color: Colors.grey.shade400,
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            'No products found',
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'No products available in this category',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.all(15.w),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 340.h, // Increased height
                          mainAxisSpacing: 15.h,
                          crossAxisSpacing: 15.w,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          return _buildProductItem(_products[index]);
                        },
                      ),
                    ),
    );
  }

  Widget _buildProductItem(Banner_model product) {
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
          // Product Image 
          Container(
            height: 160.h, 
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
          
          // Product Info 
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Text Content Column
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Title 
                      Container(
                        height: 40.h, 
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
                      
                      // Product Price
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      
                   
                      if (product.description != null && product.description!.isNotEmpty)
                        Container(
                          height: 32.h, 
                          child: Text(
                            _getShortDescription(product.description!),
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.grey.shade600,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                  
                  // Buy Now Button
                  GestureDetector(
                    onTap: () => _checkoutFromCategory(context, product),
                    child: Container(
                      width: double.infinity,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Center(
                        child: Text(
                          'Buy Now',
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
          ),
        ],
      ),
    );
  }

  String _getShortDescription(String description) {
    
    if (description.length > 80) {
      return '${description.substring(0, 80)}...';
    }
    return description;
  }
}