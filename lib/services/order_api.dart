import 'dart:convert';
import 'package:http/http.dart' as http;

class OrderAPI {
  static Future<bool> createOrder(Map<String, dynamic> orderData) async {
    final url = Uri.parse('https://prajnabyparth.com/api/orders/create/');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(orderData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Order Created: ${response.body}");
        return true;
      } else {
        print("Order failed: ${response.statusCode} ${response.body}");
        return false;
      }
    } catch (e) {
      print("Order Error: $e");
      return false;
    }
  }
}
