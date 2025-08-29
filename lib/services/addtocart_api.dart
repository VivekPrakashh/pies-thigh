import 'dart:convert';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddToCartApi {
  Future<AddtocartModel?> addToCart({
    required String userId,
    required String productId,
    required int quantity,
    required String size,
    required double price,
    required double discountPrice,
    required VoidCallback onUnauthorized, // pass a callback for redirection
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      onUnauthorized();
      throw Exception('User not logged in');
    }

    final url = Uri.parse('https://prajnabyparth.com/api/add-to-cart/');

    print('Add to Cart Request:');
    print('Token: $token');
    print('User ID: $userId');
    print('Product ID: $productId');
    print('Quantity: $quantity');
    print('Size: $size');
    print('Price: $price');
    print('Discount Price: $discountPrice');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "userId": int.parse(userId),
        "cartItems": [
          {
            "product": productId,
            "quantity": quantity,
            "size": size,
            "price": price,
            "discount_price": discountPrice,
          },
        ],
      }),
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body);
      return AddtocartModel.fromJson(json);
    } else if (response.statusCode == 401) {
      // 🚨 Token expired or invalid — log user out
      await prefs.clear();
      await prefs.remove('token');
      await prefs.remove('refresh_token');
      await prefs.remove('userId');
      onUnauthorized(); // trigger logout redirection
      return null;
    } else {
      throw Exception(
        'Failed to add to cart. Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }
}
