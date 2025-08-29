import 'package:flutter/material.dart';
import 'package:piesnthighs/model/addaddress_model.dart';
import 'package:piesnthighs/services/addaddressapi.dart';
import 'package:piesnthighs/services/addressapi.dart'; // Needed for update

class AddAddressProvider with ChangeNotifier {
  bool _isLoading = false;
  AddAddressModel? _addressResponse;

  bool get isLoading => _isLoading;
  AddAddressModel? get addressResponse => _addressResponse;

  // 🔸 ADD Address (already exists)
  Future<void> addAddress({
    required String fullAddress,
    required String landmark,
    required String pincode,
    required String receiverName,
    required String receiverMobile,
    required String email,
    required String custId,
  }) async {
    _isLoading = true;
    notifyListeners();

    final response = await AddAddressAPI.createAddress(
      fullAddress: fullAddress,
      landmark: landmark,
      pincode: pincode,
      receiverName: receiverName,
      receiverMobile: receiverMobile,
      email: email,
      custId: custId,
    );

    if (response != null) {
      _addressResponse = response;
    }

    _isLoading = false;
    notifyListeners();
  }

  // 🔄 UPDATE Address (newly added)
  Future<bool> updateAddressAPI(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    _isLoading = true;
    notifyListeners();

    final result = await AddressAPI.updateAddress(addressId, data);

    _isLoading = false;
    notifyListeners();

    return result;
  }
}
