import 'package:flutter_shopping_app_with_api/data/model/banner.dart';

abstract class CartState {}

class CartInitialState extends CartState {}

class CartLoadingState extends CartState {}

class CartLoadedState extends CartState {
  final List<Banner_model> cartItems;
  final double totalPrice;

  CartLoadedState({required this.cartItems, required this.totalPrice});
}

class CartErrorState extends CartState {
  final String errorMessage;

  CartErrorState(this.errorMessage);
}