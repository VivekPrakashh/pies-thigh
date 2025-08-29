import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/screens/productscreen.dart';
import 'package:piesnthighs/shimmer/homeshimmer.dart';
import 'package:provider/provider.dart';

class Bestsellers extends StatelessWidget {
  const Bestsellers({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<HomeProvider>(context);

    if (productProvider.isLoading) {
      return const Center(child: BestsellerShimmer());
    }

    final products = productProvider.products;

    if (products.isEmpty) {
      return const Center(child: Text("No products found"));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 240,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 10,
          itemBuilder: (context, index) {
            final product = products[index]; // now `product` is in scope here

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) =>
                            Productscreen(product: product, selectedIndex: 0),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 120,
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child:
                              product.productImages.isNotEmpty
                                  ? Image.memory(
                                    base64Decode(product.productImages.first),
                                    fit: BoxFit.cover,
                                  )
                                  : Image.asset(
                                    'assets/logo.png.png',
                                    fit: BoxFit.cover,
                                  ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        product.category.name,
                        style: const TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 12,
                          color: Color(0xff777777),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Flexible(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      RatingBar.builder(
                        itemSize: 20,
                        initialRating: double.tryParse(product.reviews) ?? 3,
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
                      Text(
                        product.servingSizes.isNotEmpty
                            ? '₹ ${product.servingSizes.first.price}'
                            : 'Price not available',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 10,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
