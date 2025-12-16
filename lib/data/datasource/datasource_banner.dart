import 'package:dio/dio.dart';
import 'package:flutter_shopping_app_with_api/data/model/banner.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:flutter_shopping_app_with_api/util/exception.dart';
import 'package:flutter_shopping_app_with_api/util/auth_config.dart';

abstract class IBannerDataSource {
  Future<List<Banner_model>> getbanner();
}

class BannerRemoteDateSource extends IBannerDataSource {
  final Dio _dio = locator.get();

  @override
  Future<List<Banner_model>> getbanner() async {
    try {
      print('🌐 Datasource: Fetching products from new API');
      
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.products}',
        queryParameters: {
          'offset': '0',
          'limit': '20', // Get 20 products
        },
        options: Options(
          headers: ApiConfig.headers,
        ),
      );

      print('🌐 Datasource: Products response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        List<Banner_model> banners = [];
        
        if (data is List) {
          banners = data.map<Banner_model>((product) {
            return Banner_model.fromNewApiJson(product);
          }).toList();
        }
        
        print('✅ Datasource: Retrieved ${banners.length} products');
        return banners;
      } else {
        throw ApiException('Failed to load products: ${response.statusCode}');
      }
    } on DioException catch (ex) {
      print('❌ Datasource: DioException - ${ex.message}');
      print('❌ Datasource: Response status: ${ex.response?.statusCode}');
      throw ApiException('Failed to load products: ${ex.message}');
    } catch (ex) {
      print('❌ Datasource: Unknown error - $ex');
      throw ApiException('Failed to load products: ${ex.toString()}');
    }
  }
}