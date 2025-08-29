import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/addressmodel.dart';

class AddressAPI {
  static const String baseUrl = 'https://prajnabyparth.com/api/address';

  static Future<AddressModel?> fetchAddresses(String custId) async {
    final url = 'https://prajnabyparth.com/api/addresses/customer/$custId/';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AddressModel.fromJson(data);
      } else {
        print('Failed to fetch addresses: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error in fetchAddresses: $e');
      return null;
    }
  }

  static Future<bool> deleteAddress(String addressId) async {
    final url = Uri.parse('$baseUrl/delete/$addressId/');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      } else {
        print('Failed to delete address: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in deleteAddress: $e');
      return false;
    }
  }

  static Future<bool> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    final url = Uri.parse('$baseUrl/update/$addressId/');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print('Failed to update address: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in updateAddress: $e');
      return false;
    }
  }
}
