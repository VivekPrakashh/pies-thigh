import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:piesnthighs/model/addtocart_model.dart';

class ViewCartApi {
  // View Cart
  Future<AddtocartModel?> fetchCart(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = Uri.parse('https://prajnabyparth.com/api/view-cart/$userId/');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('View Cart Status: ${response.statusCode}');
    print('View Cart Body: ${response.body}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return AddtocartModel.fromJson(json);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized');
    } else {
      throw Exception('Failed to fetch cart');
    }
  }

  // 🔴 Delete Cart Item
  Future<bool> deleteCartItem({
    required String userId,
    required int itemId,
    required double price,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = Uri.parse(
      'https://prajnabyparth.com/api/cart/$userId/item/$itemId/$price/delete/',
    );

    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('Delete Cart Item Status: ${response.statusCode}');
    print('Delete Cart Item Body: ${response.body}');

    return response.statusCode == 204 || response.statusCode == 200;
  }
}
