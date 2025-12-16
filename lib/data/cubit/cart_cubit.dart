
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_state.dart';
import 'package:flutter_shopping_app_with_api/data/model/banner.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitialState()) {
    _loadCartFromStorage();
  }

  List<Banner_model> _cartItems = [];
  final SharedPreferences _sharedPreferences = locator.get();

  List<Banner_model> get cartItems => _cartItems;

  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      total += item.price;
    }
    return total;
  }

  void _saveCartToStorage() {
    try {
      final cartData = _cartItems.map((item) => {
        'id': item.id,
        'title': item.title,
        'price': item.price,
        'thumbnail': item.thumbnail,
        'description': item.description,
        'collectionId': item.collectionId,
      }).toList();
      
      _sharedPreferences.setString('cart_items', json.encode(cartData));
      print('💾 Cart saved to storage: ${_cartItems.length} items');
    } catch (e) {
      print('❌ Error saving cart: $e');
    }
  }

  void _loadCartFromStorage() {
    try {
      final cartJson = _sharedPreferences.getString('cart_items');
      if (cartJson != null && cartJson.isNotEmpty) {
        final List<dynamic> cartData = json.decode(cartJson);
        _cartItems = cartData.map((item) => Banner_model(
          item['collectionId'] ?? 'products',
          item['id'] ?? '',
          item['thumbnail'] ?? '',
          title: item['title'] ?? '',
          price: (item['price'] as num).toDouble(),
          description: item['description'],
        )).toList();
        
        print('📦 Cart loaded from storage: ${_cartItems.length} items');
        emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
      } else {
        emit(CartInitialState());
      }
    } catch (e) {
      print('❌ Error loading cart: $e');
      emit(CartInitialState());
    }
  }

  void loadCart() {
    if (_cartItems.isEmpty) {
      _loadCartFromStorage();
    } else {
      emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
    }
  }

  void addToCart(Banner_model product) {
    _cartItems.add(product);
    _saveCartToStorage();
    emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
    print('🛒 Added to cart: ${product.title} - Total items: ${_cartItems.length}');
  }

  void removeFromCart(int index) {
    if (index >= 0 && index < _cartItems.length) {
      final removedItem = _cartItems[index];
      _cartItems.removeAt(index);
      _saveCartToStorage();
      emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
      print('🗑️ Removed from cart: ${removedItem.title}');
    }
  }

  void increaseQuantity(int index) {
    if (index >= 0 && index < _cartItems.length) {
      final item = _cartItems[index];
      _cartItems.add(item); 
      _saveCartToStorage();
      emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
      print('➕ Increased quantity: ${item.title}');
    }
  }

  void decreaseQuantity(int index) {
    if (index >= 0 && index < _cartItems.length) {
      final item = _cartItems[index];
      _cartItems.removeAt(index);
      _saveCartToStorage();
      emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
      print('➖ Decreased quantity: ${item.title}');
    }
  }

  void clearCart() {
    _cartItems.clear();
    _sharedPreferences.remove('cart_items');
    emit(CartLoadedState(cartItems: _cartItems, totalPrice: totalPrice));
    print('🛒 Cart cleared');
  }

  int getItemCount(String productId) {
    return _cartItems.where((item) => item.id == productId).length;
  }

  List<Banner_model> getUniqueItems() {
    // Get unique items for display (grouping same products)
    final uniqueItems = <Banner_model>[];
    final seenIds = <String>{};
    
    for (var item in _cartItems) {
      if (!seenIds.contains(item.id)) {
        uniqueItems.add(item);
        seenIds.add(item.id);
      }
    }
    
    return uniqueItems;
  }
}