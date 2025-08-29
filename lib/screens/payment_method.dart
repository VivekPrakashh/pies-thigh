import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/model/addressmodel.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/providers/coupon_provider.dart';
import 'package:piesnthighs/screens/thankyou_screen.dart';
import 'package:piesnthighs/services/order_api.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentMethod extends StatefulWidget {
  final double totalPrice;
  final List<CartItem> cartItems;
  final AddressData address;
  const PaymentMethod({
    super.key,
    required this.cartItems,
    required this.address,
    required this.totalPrice,
  });

  @override
  State<PaymentMethod> createState() => _PaymentMethodState();
}

class _PaymentMethodState extends State<PaymentMethod> {
  double calculateSubtotal(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + widget.totalPrice);
  }

  int selectedIndex = -1;
  bool isLoading = false;

  late Razorpay _razorpay; // ✅ Razorpay instance

  final List<Map<String, dynamic>> paymentOptions = [
    {'title': 'Cash On Delivery', 'icon': Icons.payments},
    {'title': 'UPI/Cards', 'icon': Icons.qr_code},
  ];

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();

    // Razorpay event listeners
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear(); // ✅ important to prevent memory leaks
    super.dispose();
  }

  /// Open Razorpay Checkout
  void openRazorpayCheckout(double finalAmount) async {
    var options = {
      'key': 'rzp_test_R7BLKnkQx6gaju', // 🔑 Replace with your Razorpay Key ID
      'amount': (finalAmount * 100).toInt(), // Razorpay accepts paise
      'name': 'Pies & Thighs',
      'description': 'Order Payment',
      'prefill': {
        'contact': widget.address.receiverMobile,
        'email': widget.address.email,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay error: $e");
    }
  }

  ///  On Razorpay Success → Create Order API call
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _createOrder("online", "success", response.paymentId);
  }

  ///  On Razorpay Failure
  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed: ${response.message}")),
    );
  }

  ///  External Wallet (like Paytm, PhonePe)
  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("External Wallet Selected: ${response.walletName}"),
      ),
    );
  }

  ///  Common Order Creation Function
  Future<void> _createOrder(
    String paymentMethod,
    String paymentStatus,
    String? paymentId,
  ) async {
    setState(() => isLoading = true);

    final couponProvider = Provider.of<CouponProvider>(context, listen: false);

    final orderItems =
        widget.cartItems.map((item) {
          return {
            "product_name": item.product.name,
            "product_image": item.product.productImagesBase64Output.first,
            "item_price": item.price,
            "discount": item.discountPrice,
            "quantity": item.quantity,
            "total": (item.price * item.quantity) - item.discountPrice,
            "product_id": item.product.id,
          };
        }).toList();

    final orderData = {
      "user": await getUserIdFromPrefs(),
      "order_items": orderItems,
      "phone_number": widget.address.receiverMobile,
      "delivery_address": widget.address.fullAddress,
      "city": "Ranchi",
      "state": "Jharkhand",
      "pincode": widget.address.pincode,
      "payment_method": paymentMethod, // cod or online
      "payment_status": paymentStatus, // pending/success
      "payment_id": paymentId ?? "", // Razorpay ID if online
      "subtotal": calculateSubtotal(widget.cartItems),
      "delivery_charge": 0,
      "discount_amount": couponProvider.discountAmount,
      "total_amount":
          '${widget.totalPrice + (widget.totalPrice * 0.18) - couponProvider.discountAmount}',
    };

    final success = await OrderAPI.createOrder(orderData);

    setState(() => isLoading = false);

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ThankyouScreen()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to create order")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final couponProvider = Provider.of<CouponProvider>(context);
    final finalAmount =
        widget.totalPrice +
        (widget.totalPrice * 0.18) -
        couponProvider.discountAmount;

    return Scaffold(
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: GestureDetector(
          onTap: () async {
            if (selectedIndex == -1) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please select a payment method')),
              );
              return;
            }

            if (selectedIndex == 0) {
              // ✅ COD Flow
              await _createOrder("cod", "pending", null);
            } else {
              // ✅ Razorpay Flow
              openRazorpayCheckout(finalAmount);
            }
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
                'Continue',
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
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            const SizedBox(height: 40),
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
                  'Choose Payment Method',
                  style: GoogleFonts.mochiyPopOne(
                    textStyle: const TextStyle(
                      fontSize: 20,
                      color: Color(0xffD17829),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 100,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.brown,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Payable Amount',
                    style: TextStyle(
                      fontFamily: 'AvenirLTStd',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.currency_rupee, color: Colors.white),
                      Text(
                        "$finalAmount",
                        style: const TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Column(
              children: List.generate(paymentOptions.length, (index) {
                final option = paymentOptions[index];
                final bool isSelected = selectedIndex == index;

                return Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      child: Container(
                        height: 70,
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border:
                              isSelected
                                  ? Border.all(
                                    width: 1.5,
                                    color: const Color(0xff634A3F),
                                  )
                                  : Border.all(
                                    width: 0,
                                    color: Colors.transparent,
                                  ),
                          color: Colors.brown.shade100,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              option['icon'],
                              color: const Color(0xff634A3F),
                              size: 30,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              option['title'],
                              style: GoogleFonts.mochiyPopOne(
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xff634A3F),
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xff634A3F),
                              size: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
