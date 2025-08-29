import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/cards/bestseller.dart';
import 'dart:convert';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/providers/addtocart_provider.dart';
import 'package:piesnthighs/providers/quantity_provider.dart';
import 'package:piesnthighs/screens/login.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Productscreen extends StatefulWidget {
  final Product product;

  final int selectedIndex;

  const Productscreen({
    super.key,
    required this.product,

    required this.selectedIndex,
  });

  @override
  State<Productscreen> createState() => _ProductscreenState();
}

class _ProductscreenState extends State<Productscreen> {
  Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  int selectedIndex = 0; // No selection initially
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final addToCartProvider = Provider.of<AddToCartProvider>(context);

    Uint8List decodeImage(String data) {
      return base64Decode(data);
    }

    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          physics: const ScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 400,
                    width: screenWidth,
                    child: Image.memory(
                      widget.product.productImages.isNotEmpty
                          ? decodeImage(widget.product.productImages.first)
                          : Uint8List(0),
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) => Image.asset(
                            'assets/logo.png.png',
                            fit: BoxFit.cover,
                          ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        // Navigator.pushReplacement(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder:
                        //         (_) => Bottomnav(initialIndex: selectedIndex),
                        //   ),
                        // );
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.white,
                              offset: Offset(5.0, 5.0),
                              blurRadius: 20,
                              spreadRadius: 2.0,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      height: 40,
                      width: 40,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.white,
                            offset: Offset(5.0, 5.0),
                            blurRadius: 20,
                            spreadRadius: 2.0,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.share),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: const TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff634A3F),
                      ),
                    ),
                    const SizedBox(height: 5),
                    RatingBar.builder(
                      itemSize: 20,
                      initialRating:
                          double.tryParse(widget.product.reviews) ?? 3,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemCount: 5,
                      itemBuilder:
                          (context, _) =>
                              const Icon(Icons.star, color: Colors.amber),
                      onRatingUpdate: (rating) {
                        print(rating);
                      },
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.currency_rupee, size: 15),
                        Builder(
                          builder: (context) {
                            if (widget.product.servingSizes.isNotEmpty) {
                              return Text(
                                widget.product.servingSizes.first.price,
                                style: GoogleFonts.mochiyPopOne(
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xff634A3F),
                                  ),
                                ),
                              );
                            } else {
                              // Log for debug
                              debugPrint(
                                "⚠️ No servingSizes or price found for product: ${widget.product.name}",
                              );
                              return const Text(
                                "Price not available",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),
                    const Text(
                      'Description: ',
                      style: TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff634A3F),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.product.description,
                      style: TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 12,
                        color: Color(0xff634A3F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text(
                          'Weight: ',
                          style: TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff634A3F),
                          ),
                        ),
                        Text(
                          widget.product.servingSizes.isNotEmpty
                              ? widget.product.servingSizes.first.size
                              : "Weight not available",
                          style: TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (widget.product.weight != null &&
                        widget.product.weight!.isNotEmpty)
                      Row(
                        children: List.generate(widget.product.weight!.length, (
                          index,
                        ) {
                          bool isSelected = selectedIndex == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedIndex = index;
                              });
                            },
                            child: Container(
                              height: 25,
                              width: 60,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? const Color(0xff00A769)
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  width: 1,
                                  color:
                                      isSelected
                                          ? const Color(0xff00A769)
                                          : const Color(0xffEEEEEE),
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  widget.product.weight.toString(),
                                  style: TextStyle(
                                    fontFamily: 'AvenirLTStd',
                                    fontSize: 14,
                                    color:
                                        isSelected
                                            ? const Color(0xffFFFFFF)
                                            : const Color(0xff777777),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    const SizedBox(height: 20),
                    Consumer<QuantityProvider>(
                      builder: (context, quantityProvider, _) {
                        int quantity = quantityProvider.getQuantity(
                          widget.product.id,
                        );
                        return Container(
                          height: 40,
                          width: 120,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              width: 1.5,
                              color: const Color(0xffEEEEEE),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              GestureDetector(
                                onTap:
                                    () => quantityProvider.decrease(
                                      widget.product.id,
                                    ),
                                child: const Icon(
                                  Icons.remove,
                                  color: Color(0xff4B5966),
                                ),
                              ),
                              Text(
                                quantity.toString(),
                                style: const TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 14,
                                  color: Color(0xff4B5966),
                                ),
                              ),
                              GestureDetector(
                                onTap:
                                    () => quantityProvider.increase(
                                      widget.product.id,
                                    ),
                                child: const Icon(
                                  Icons.add,
                                  color: Color(0xff4B5966),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () async {
                        final provider = Provider.of<AddToCartProvider>(
                          context,
                          listen: false,
                        );

                        // skip action if already adding
                        if (provider.isLoading) return;

                        bool loggedIn = await isUserLoggedIn();

                        if (!loggedIn) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Login()),
                          );
                          return;
                        }

                        final userId = await getUserIdFromPrefs();

                        if (userId.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Session expired. Please log in again.",
                              ),
                            ),
                          );

                          final prefs = await SharedPreferences.getInstance();
                          await prefs.clear();

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => const Login(fromProductScreen: true),
                            ),
                            (route) => false,
                          );
                          return;
                        }

                        final productId = widget.product.id;
                        final quantity = Provider.of<QuantityProvider>(
                          context,
                          listen: false,
                        ).getQuantity(productId);

                        final selectedServing =
                            widget.product.servingSizes.isNotEmpty
                                ? widget.product.servingSizes.first
                                : null;

                        if (selectedServing == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "No size available for this product",
                              ),
                            ),
                          );
                          return;
                        }

                        final size = selectedServing.size;
                        final price =
                            double.tryParse(selectedServing.price.toString()) ??
                            0.0;
                        final discountPrice =
                            double.tryParse(
                              selectedServing.discountPrice.toString(),
                            ) ??
                            0.0;

                        // final provider = Provider.of<AddToCartProvider>(
                        //   context,
                        //   listen: false,
                        // );

                        await provider.addToCart(
                          userId: userId,
                          productId: productId.toString(),
                          quantity: quantity,
                          size: size,
                          price: price,
                          discountPrice: discountPrice,
                          onUnauthorized: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const Login(),
                              ),
                              (route) => false,
                            );
                          },
                        );

                        if (provider.errorMessage == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Product added to cart"),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Error: ${provider.errorMessage}"),
                            ),
                          );
                        }
                      },
                      child: Consumer<AddToCartProvider>(
                        builder: (context, provider, _) {
                          return Container(
                            height: 40,
                            width: 160,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: const Color(0xff4B5966),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                width: 1.5,
                                color: const Color(0xffEEEEEE),
                              ),
                            ),
                            child: Center(
                              child:
                                  provider.isLoading
                                      ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                      : const Text(
                                        'ADD TO CART',
                                        style: TextStyle(
                                          fontFamily: 'AvenirLTStd',
                                          fontSize: 14,
                                          color: Color(0xffFFFFFF),
                                        ),
                                      ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'You May ',
                          style: GoogleFonts.mochiyPopOne(
                            textStyle: const TextStyle(
                              fontSize: 16,
                              color: Color(0xff634A3F),
                            ),
                          ),
                        ),
                        Text(
                          ' Also Like',
                          style: GoogleFonts.mochiyPopOne(
                            textStyle: const TextStyle(
                              fontSize: 16,
                              color: Color(0xffD17829),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Looking for more indulgence? Try these delicious treats handpicked for you!',
                      style: TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 12,
                        color: Color(0xff634A3F),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Random Product
                    Bestsellers(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
