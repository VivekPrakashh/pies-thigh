import 'package:flutter/material.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/services/addtocart_api.dart';

class AddToCartProvider extends ChangeNotifier {
  final AddToCartApi _api = AddToCartApi();
  AddtocartModel? cartData;
  bool isLoading = false;
  String? errorMessage;

  Future<void> addToCart({
    required String userId,
    required String productId,
    required int quantity,
    required String size,
    required double price,
    required double discountPrice,
    required VoidCallback onUnauthorized, // <-- use this correctly
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.addToCart(
        userId: userId,
        productId: productId,
        quantity: quantity,
        size: size,
        price: price,
        discountPrice: discountPrice,
        onUnauthorized: onUnauthorized, // <-- just pass it
      );
      cartData = response;
    } catch (e) {
      errorMessage = 'Failed to add to cart: $e';
      print('Add to Cart Error: $e');
    }

    isLoading = false;
    notifyListeners();
  }
}
