import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/coupon_model.dart';

class CouponAPI {
  static Future<List<Coupon>> fetchCoupons() async {
    final url = Uri.parse('https://prajnabyparth.com/api/coupons/');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List results = jsonData['results'];
        return results.map((e) => Coupon.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load coupons');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
