class AddressModel {
  final String message;
  final List<AddressData> data;

  AddressModel({required this.message, required this.data});

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      message: json['message'],
      data: List<AddressData>.from(
        json['data'].map((item) => AddressData.fromJson(item)),
      ),
    );
  }
}

class AddressData {
  final String id;
  final String fullAddress;
  final String landmark;
  final String pincode;
  final String receiverName;
  final String receiverMobile;
  final String email;
  final String custId;

  AddressData({
    required this.id,
    required this.fullAddress,
    required this.landmark,
    required this.pincode,
    required this.receiverName,
    required this.receiverMobile,
    required this.email,
    required this.custId,
  });

  factory AddressData.fromJson(Map<String, dynamic> json) {
    return AddressData(
      id: json['id'],
      fullAddress: json['full_address'],
      landmark: json['landmark'],
      pincode: json['pincode'],
      receiverName: json['receiver_name'],
      receiverMobile: json['receiver_mobile'],
      email: json['email'],
      custId: json['custId'],
    );
  }
}
