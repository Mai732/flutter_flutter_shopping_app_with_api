import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/category_state.dart';
import 'package:flutter_shopping_app_with_api/util/auth_config.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final Dio _dio = Dio();
  
  CategoryCubit() : super(CategoryInitState());

  Future<void> getCategories() async {
    emit(CategoryLoadingState());
    try {
      print('🌐 Fetching categories from API');
      
      final response = await _dio.get(
        '${ApiConfig.baseUrl}categories',
        options: Options(
          headers: ApiConfig.headers,
        ),
      );

      print('🌐 Categories response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        List<Map<String, dynamic>> categories = [];
        
        if (data is List) {
          categories = data.map<Map<String, dynamic>>((category) {
            // Get the image URL properly from API
            String imageUrl = '';
            
            if (category['image'] is String) {
              imageUrl = category['image'];
            } else if (category['image'] is List && category['image'].isNotEmpty) {
              imageUrl = category['image'][0] is String ? category['image'][0] : '';
            }
            
            // If no image from API, use a placeholder
            if (imageUrl.isEmpty) {
              imageUrl = 'https://via.placeholder.com/150/CCCCCC/FFFFFF?text=No+Image';
            }
            
            return {
              'id': category['id']?.toString() ?? '',
              'name': category['name']?.toString() ?? 'Unknown Category',
              'image': imageUrl,
            };
          }).toList();
        }
        
        print('✅ Retrieved ${categories.length} categories from API');
        emit(CategorySuccessState(categories));
      } else {
        emit(CategoryErrorState('Failed to load categories: ${response.statusCode}'));
      }
    } catch (ex) {
      print('❌ Error fetching categories: $ex');
      emit(CategoryErrorState('Failed to load categories: ${ex.toString()}'));
    }
  }
}