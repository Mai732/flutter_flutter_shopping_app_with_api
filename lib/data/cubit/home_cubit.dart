import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/home_state.dart';
import 'package:flutter_shopping_app_with_api/data/repository/banner_repository.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';

class HomeCubit extends Cubit<HomeState> {
  final IbannerRepository _bannerRepository = locator.get();
  
  HomeCubit() : super(HomeInitState());

  Future<void> getInitializeData() async {
    // Always emit loading state first
    emit(HomeLoadingState());
    
    try {
      print('🔄 HomeCubit: Loading featured products...');
      final bannerList = await _bannerRepository.getbanner();
      
      bannerList.fold(
        (error) {
          print('❌ HomeCubit: Error loading products: $error');
          emit(HomeRequestSuccessState(Left('Failed to load featured products: $error')));
        },
        (products) {
          print('✅ HomeCubit: Successfully loaded ${products.length} products');
          emit(HomeRequestSuccessState(Right(products)));
        },
      );
    } catch (e) {
      print('❌ HomeCubit: Exception loading products: $e');
      emit(HomeRequestSuccessState(Left('Failed to load featured products: ${e.toString()}')));
    }
  }

  // Force refresh method
  Future<void> refreshData() async {
    await getInitializeData();
  }
}