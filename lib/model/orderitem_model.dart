class OrderItem {
  final String productName;
  final int quantity;
  final String itemPrice;
  final String discount;
  final String total;

  OrderItem({
    required this.productName,
    required this.quantity,
    required this.itemPrice,
    required this.discount,
    required this.total,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productName: json['product_name'],
      quantity: json['quantity'],
      itemPrice: json['item_price'],
      discount: json['discount'],
      total: json['total'],
    );
  }
}
