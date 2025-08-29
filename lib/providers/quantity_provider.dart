import 'package:flutter/material.dart';

class QuantityProvider extends ChangeNotifier {
  final Map<int, int> _quantities = {}; // productId -> quantity

  int getQuantity(int productId) => _quantities[productId] ?? 1;

  void setQuantity(int productId, int quantity) {
    _quantities[productId] = quantity;
    notifyListeners();
  }

  void increase(int productId) {
    _quantities[productId] = getQuantity(productId) + 1;
    notifyListeners();
  }

  void decrease(int productId) {
    final current = getQuantity(productId);
    if (current > 1) {
      _quantities[productId] = current - 1;
      notifyListeners();
    }
  }
}
