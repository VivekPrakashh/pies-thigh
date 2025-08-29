import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/product_model.dart';

class SearchService {
  static const String baseUrl = 'https://prajnabyparth.com/api';

  static Future<List<Product>> searchProducts(String query) async {
    final url = Uri.parse('$baseUrl/search-products/?q=$query');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List products = data['results'];
        print(jsonEncode(data['results']));
        return products.map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception('Failed to search products: ${response.statusCode}');
      }
    } catch (e) {
      print("Search error: $e");
      return [];
    }
  }
}
