import 'package:flutter/material.dart';
import 'package:piesnthighs/model/addressmodel.dart';
import 'package:piesnthighs/services/addressapi.dart';

class AddressProvider with ChangeNotifier {
  bool _isLoading = false;
  List<AddressData> _addresses = [];

  bool get isLoading => _isLoading;
  List<AddressData> get addresses => _addresses;

  Future<void> loadAddresses(String custId) async {
    _isLoading = true;
    notifyListeners();

    final response = await AddressAPI.fetchAddresses(custId);

    if (response != null) {
      _addresses = response.data;
    } else {
      _addresses = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> deleteAddress(String addressId) async {
    _isLoading = true;
    notifyListeners();

    final result = await AddressAPI.deleteAddress(addressId);

    _isLoading = false;
    notifyListeners();

    return result;
  }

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
