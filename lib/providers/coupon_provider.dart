import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../model/coupon_model.dart';
import 'package:collection/collection.dart';

class CouponProvider with ChangeNotifier {
  List<Coupon> _coupons = [];
  Coupon? _appliedCoupon;
  double _discountAmount = 0.0;

  List<Coupon> get coupons => _coupons;
  double get discountAmount => _discountAmount;
  Coupon? get appliedCoupon => _appliedCoupon;

  Future<void> loadCoupons() async {
    final response = await http.get(
      Uri.parse('https://prajnabyparth.com/api/coupons/'),
    );
    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      _coupons = List<Coupon>.from(
        jsonData['results'].map((item) => Coupon.fromJson(item)),
      );
      notifyListeners();
    }
  }

  Future<bool> applyCoupon(String code) async {
    await loadCoupons(); // If not already loaded
    final match = _coupons.firstWhereOrNull(
      (c) => c.code.toLowerCase() == code.toLowerCase() && c.active,
    );

    if (match != null) {
      _discountAmount = double.tryParse(match.discount) ?? 0.0;
      _appliedCoupon = match;
      notifyListeners();
      return true;
    } else {
      _discountAmount = 0.0;
      _appliedCoupon = null;
      notifyListeners();
      return false;
    }
  }
}
