import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/model/addressmodel.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/providers/cart_provider.dart';
import 'package:piesnthighs/providers/coupon_provider.dart';
import 'package:piesnthighs/screens/payment_method.dart';
import 'package:provider/provider.dart';

class Checkout extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;
  final AddressData address;

  const Checkout({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.address,
  });

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  final double _couponDiscount = 0.0;
  final String _appliedCouponCode = '';

  void showCouponDialog(BuildContext context) {
    final provider = Provider.of<CouponProvider>(context, listen: false);
    TextEditingController couponController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Apply Coupon",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        width: 150,
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1),
                        ),
                        child: TextField(
                          controller: couponController,
                          decoration: InputDecoration(
                            hintText: "Enter Coupon Code",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xffD17829),
                      ),
                      onPressed: () async {
                        bool applied = await provider.applyCoupon(
                          couponController.text.trim(),
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              applied
                                  ? "Coupon applied!"
                                  : "Invalid or inactive coupon",
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Apply",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  "Available Coupons",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                FutureBuilder(
                  future: provider.loadCoupons(),
                  builder: (context, snapshot) {
                    final coupons = provider.coupons;
                    if (coupons.isEmpty) return const Text("No Coupons Found");
                    return Column(
                      children:
                          coupons.map((coupon) {
                            return GestureDetector(
                              onTap: () async {
                                bool applied = await provider.applyCoupon(
                                  coupon.code,
                                );
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      applied
                                          ? "Coupon Applied: ${coupon.code}"
                                          : "Invalid or inactive coupon",
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: const EdgeInsets.symmetric(vertical: 5),
                                padding: const EdgeInsets.all(8),

                                child: Text(
                                  "${coupon.code} - ₹${coupon.discount} off",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = context.watch<CartProvider>().cart?.cartItems ?? [];
    final couponProvider = Provider.of<CouponProvider>(context);

    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => PaymentMethod(
                        totalPrice: widget.totalPrice,
                        cartItems: widget.cartItems,
                        address: widget.address,
                      ),
                ),
              );
            },
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color(0xffD17829),
              ),
              child: const Align(
                alignment: Alignment.center,
                child: Text(
                  'Continue to Payment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.arrow_back_ios_new),
                  ),
                  Text(
                    'Checkout',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 20,
                        color: Color(0xffD17829),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40, width: 40),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'Shipping ',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Color(0xff634A3F),
                      ),
                    ),
                  ),
                  Text(
                    'Address',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Color(0xffD17829),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(Icons.location_on),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receiver: ${widget.address.receiverName}',
                        style: TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xff777777),
                        ),
                      ),
                      SizedBox(height: 5),
                      SizedBox(
                        width: 260,

                        child: Text(
                          'Delivering to: ${widget.address.fullAddress}',

                          style: TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 12,
                            color: Color(0xff777777),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Phone: ${widget.address.receiverMobile}',
                        style: TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 12,
                          color: Color(0xff777777),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 30,
                      width: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          width: 1,
                          color: const Color(0xff777777),
                        ),
                      ),
                      child: const Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Change',
                          style: TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff777777),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Text(
                    'Order',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Color(0xff634A3F),
                      ),
                    ),
                  ),
                  Text(
                    'List',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Color(0xffD17829),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Column(
                children:
                    cartItems.map((item) => Orderlist(item: item)).toList(),
              ),

              const SizedBox(height: 20),
              Divider(thickness: 1, color: Colors.grey),
              Row(
                children: [
                  const Text(
                    "Sub Total",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ ${widget.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "Delivery Charges:",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ 0.00',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "GST Charges: 18% :",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ ${widget.totalPrice * 18 / 100}',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "Coupon",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // Text(
                  //    '₹ ${widget.totalPrice*18/100}',
                  //   style: const TextStyle(
                  //     fontFamily: 'AvenirLTStd',
                  //     fontSize: 16,
                  //     fontWeight: FontWeight.w900,
                  //     color: Color(0xff634A3F),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "Coupon Discount:",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ ${couponProvider.discountAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "Apply Coupon",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),

                  InkWell(
                    onTap: () {
                      showCouponDialog(context);
                    },
                    child: Text(
                      "Apply Coupon",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),
              Row(
                children: [
                  const Text(
                    "Total Amount",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ ${widget.totalPrice + (widget.totalPrice * 0.18) - couponProvider.discountAmount}',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Orderlist extends StatelessWidget {
  final CartItem item;

  const Orderlist({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    /// Detect if image is Base64 or URL
    final imageString = item.product.productImagesBase64Output.first;
    final isBase64 = !imageString.startsWith("http");

    return Column(
      children: [
        Container(
          height: 70,
          width: screenWidth,
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xffFFFFFF),
          ),
          child: Row(
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadiusDirectional.only(
                    bottomStart: Radius.circular(10),
                    topStart: Radius.circular(10),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadiusDirectional.only(
                    bottomStart: Radius.circular(10),
                    topStart: Radius.circular(10),
                  ),
                  child:
                      isBase64
                          ? Image.memory(
                            base64Decode(imageString),
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    Image.asset('assets/arrivals.png'),
                          )
                          : Image.network(
                            imageString,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    Image.asset('assets/arrivals.png'),
                          ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      item.product.name,
                      style: const TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff634A3F),
                      ),
                    ),
                  ),
                  Text(
                    'Qty: ${item.quantity}',
                    style: const TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 14,
                      color: Color(0xff777777),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.currency_rupee, size: 15),
                      Text(
                        item.price.toStringAsFixed(2),
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 12,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
