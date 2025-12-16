import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_shopping_app_with_api/data/datasource/datasource_auth.dart';
import 'package:flutter_shopping_app_with_api/data/datasource/datasource_banner.dart';
import 'package:flutter_shopping_app_with_api/data/repository/auth_repository.dart';
import 'package:flutter_shopping_app_with_api/data/repository/banner_repository.dart';
import 'package:flutter_shopping_app_with_api/util/dio.dart';

var locator = GetIt.instance;

Future<void> getInitit() async {
  await _initComponents();
  await _initDatasources();
  await _initRepository();
}
// Dio HTTP client for API calls
Future<void> _initComponents() async {
  locator.registerSingleton<Dio>(DioProvider.createDioWithRapidAPI());
  locator.registerSingleton<SharedPreferences>(
    await SharedPreferences.getInstance(),
  );
  locator.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  locator.registerSingleton<SupabaseClient>(Supabase.instance.client);
}

Future<void> _initDatasources() async {
  locator.registerFactory<IAuthenticationDatasource>(() => AuthenticationRemote());
  locator.registerFactory<IBannerDataSource>(() => BannerRemoteDateSource());
}

Future<void> _initRepository() async {
  locator.registerFactory<IAuthRepository>(() => AuthenticationRepository());
  locator.registerFactory<IbannerRepository>(() => BannerRepository());
}