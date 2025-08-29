import 'package:flutter/material.dart';

import 'package:piesnthighs/model/myorder_model.dart';

import 'package:piesnthighs/services/myorder_api.dart';

class MyOrderProvider with ChangeNotifier {
  List<MyOrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<MyOrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadOrders(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await MyOrderApi.fetchOrders(userId);
    } catch (e) {
      _error = 'Failed to fetch orders: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
