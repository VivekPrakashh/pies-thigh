import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/myorder_model.dart';

class MyOrderApi {
  static Future<List<MyOrderModel>> fetchOrders(String userId) async {
    final encodedId = base64.encode(utf8.encode(userId));
    final url = Uri.parse(
      'https://prajnabyparth.com/api/orders/my-orders/$encodedId',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['results'];
        return List<MyOrderModel>.from(
          results.map((order) => MyOrderModel.fromJson(order)),
        );
      } else {
        print("Failed to load orders: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Error fetching orders: $e");
      return [];
    }
  }
}
