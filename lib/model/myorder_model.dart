import 'package:piesnthighs/model/orderitem_model.dart';

class MyOrderModel {
  final int id;
  final int user;
  final String userName;
  final List<OrderItem> orderItems;
  final String deliveryAddress;
  final String city;
  final String state;
  final String pincode;
  final String phoneNumber;
  final String paymentMethod;
  final String paymentStatus;
  final String? transactionId;
  final String? couponCode;
  final String discountAmount;
  final String totalAmount;
  final String createdAt;
  final String updatedAt;
  final String orderStatus;

  MyOrderModel({
    required this.id,
    required this.user,
    required this.userName,
    required this.orderItems,
    required this.deliveryAddress,
    required this.city,
    required this.state,
    required this.pincode,
    required this.phoneNumber,
    required this.paymentMethod,
    required this.paymentStatus,
    this.transactionId,
    this.couponCode,
    required this.discountAmount,
    required this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
    required this.orderStatus,
  });

  factory MyOrderModel.fromJson(Map<String, dynamic> json) {
    return MyOrderModel(
      id: json['id'],
      user: json['user'],
      userName: json['user_name'],
      orderItems: List<OrderItem>.from(
        json['order_items'].map((item) => OrderItem.fromJson(item)),
      ),
      deliveryAddress: json['delivery_address'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      phoneNumber: json['phone_number'],
      paymentMethod: json['payment_method'],
      paymentStatus: json['payment_status'],
      transactionId: json['transaction_id'],
      couponCode: json['coupon_code'],
      discountAmount: json['discount_amount'],
      totalAmount: json['total_amount'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      orderStatus: json['order_status'],
    );
  }
}
