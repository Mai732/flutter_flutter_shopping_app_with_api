import 'package:dio/dio.dart';
import 'package:flutter_shopping_app_with_api/util/auth_config.dart';

class DioProvider {
  static Dio createDioWithoutHeader() {
    return Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (status) {
        return status! < 500;
      },
      headers: ApiConfig.headers,
    ));
  }

  static Dio createDioWithRapidAPI() {
    return Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: ApiConfig.headers,
      validateStatus: (status) {
        return status! < 500;
      },
    ));
  }
}