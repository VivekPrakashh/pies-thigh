class Coupon {
  final int id;
  final String code;
  final String discount;
  final bool active;

  Coupon({
    required this.id,
    required this.code,
    required this.discount,
    required this.active,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'],
      discount: json['discount'],
      active: json['active'],
    );
  }
}
