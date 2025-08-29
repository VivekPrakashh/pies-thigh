import 'package:flutter/material.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/services/cart_api.dart';

class CartProvider with ChangeNotifier {
  AddtocartModel? cart;
  bool isLoading = false;
  String? errorMessage;

  final ViewCartApi _api = ViewCartApi();

  List<CartItem> get cartItems => cart?.cartItems ?? [];

  /// 🔄 Update quantity locally
  void updateCartQuantity(int productId, int newQuantity) {
    if (cart != null && cart!.cartItems.isNotEmpty) {
      final index = cart!.cartItems.indexWhere(
        (item) => item.product.id == productId,
      );
      if (index != -1) {
        cart!.cartItems[index].quantity = newQuantity;
        notifyListeners();
      }
    }
  }

  /// 🔄 Load cart from API (with force option)
  Future<void> loadCart(
    String userId, {
    required Function onUnauthorized,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && cart != null && cart!.cartItems.isNotEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      cart = await _api.fetchCart(userId);
      errorMessage = null;
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        onUnauthorized();
      } else {
        errorMessage = e.toString();
      }
    }

    isLoading = false;
    notifyListeners();
  }

  /// 🧹 Clear cart data (on logout or user switch)
  void clearCart() {
    cart = null;
    errorMessage = null;
    notifyListeners();
  }

  /// ❌ Delete item from cart and reload
  Future<bool> deleteItem({
    required String userId,
    required int itemId,
    required double price,
  }) async {
    isLoading = true;
    notifyListeners();

    final success = await _api.deleteCartItem(
      userId: userId,
      itemId: itemId,
      price: price,
    );

    if (success) {
      await loadCart(userId, onUnauthorized: () {}, forceRefresh: true);
    }

    isLoading = false;
    notifyListeners();
    return success;
  }
}
