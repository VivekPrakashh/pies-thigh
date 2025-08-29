import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/addaddress_model.dart';

class AddAddressAPI {
  static Future<AddAddressModel?> createAddress({
    required String fullAddress,
    required String landmark,
    required String pincode,
    required String receiverName,
    required String receiverMobile,
    required String email,
    required String custId,
  }) async {
    const url = 'https://prajnabyparth.com/api/address/create/';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_address': fullAddress,
          'landmark': landmark,
          'pincode': pincode,
          'receiver_name': receiverName,
          'receiver_mobile': receiverMobile,
          'email': email,
          'custId': custId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        return AddAddressModel.fromJson(json);
      } else {
        print('Failed to add address: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error in AddAddressAPI: $e');
      return null;
    }
  }
}
