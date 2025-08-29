import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/cards/bestseller.dart';
import 'package:piesnthighs/cards/cakes.dart';
import 'package:piesnthighs/cards/modalbottomsheet.dart';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/screens/productscreen.dart';
import 'package:provider/provider.dart';

class Catog2 extends StatefulWidget {
  final String categoryName; // add this

  const Catog2({super.key, required this.categoryName});

  @override
  State<Catog2> createState() => _Catog2State();
}

class _Catog2State extends State<Catog2> {
  bool _isFiltering = true;
  List<Product> localFilteredProducts = [];
  RangeValues _currentRangeValues = const RangeValues(100, 2000);

  bool _localLoading = true;

  @override
  void initState() {
    super.initState();
    _currentRangeValues = const RangeValues(100, 2000);

    Future.delayed(Duration.zero, () async {
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);

      // Wait until products are loaded
      if (homeProvider.products.isEmpty) {
        await homeProvider.loadHomeData(); // Wait to fetch
      }

      // Now filter category + price
      homeProvider.filterProductsByCategory(widget.categoryName.toLowerCase());
      _filterByPrice(homeProvider.filteredProducts);

      setState(() {
        _localLoading = false;
      });
    });
  }

  void _filterByPrice(List<Product> products) {
    setState(() {
      _isFiltering = true;
    });

    final filtered =
        products.where((product) {
          final price = double.tryParse(product.servingSizes.first.price);
          return price != null &&
              price >= _currentRangeValues.start &&
              price <= _currentRangeValues.end;
        }).toList();

    setState(() {
      localFilteredProducts = filtered;
      _isFiltering = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final provider = Provider.of<HomeProvider>(context);
    // if (provider.isLoading) {
    //   return const Center(child: CircularProgressIndicator());
    // }

    // final filtered = provider.filteredProducts;

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back_ios_new),
                ),
                Text(
                  widget.categoryName,
                  style: GoogleFonts.mochiyPopOne(
                    textStyle: const TextStyle(
                      fontSize: 20,
                      color: Color(0xffD17829),
                    ),
                  ),
                ),
                const SizedBox(width: 24), // Placeholder to balance the row
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 40,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade400,
                  offset: const Offset(5.0, 5.0),
                  blurRadius: 5.0,
                  spreadRadius: 5.0,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: const BoxDecoration(color: Color(0xff634A3F)),
                  child: const Icon(
                    Icons.widgets,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                SortByWithPriceSlider(
                  initialRange: _currentRangeValues,
                  onApply: (RangeValues selectedRange) {
                    setState(() {
                      _currentRangeValues = selectedRange;
                    });
                    final products = provider.filteredProducts;
                    _filterByPrice(products);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    SizedBox(
                      height: 155,
                      width: screenWidth,
                      child: Image.asset('assets/banner2.png'),
                    ),

                    const SizedBox(height: 10),

                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _localLoading
                            ? const Center(child: CircularProgressIndicator())
                            : localFilteredProducts.isEmpty
                            ? const Center(child: Text("No products found."))
                            : GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: localFilteredProducts.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 5,
                                    mainAxisSpacing: 5,
                                    childAspectRatio: .7,
                                  ),
                              itemBuilder: (context, index) {
                                final product = localFilteredProducts[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: CatogProduct(
                                    index: index,
                                    category: widget.categoryName,
                                    name: product.name,
                                    image: product.productImages.first,
                                    price: product.servingSizes.first.price,
                                    rating:
                                        double.tryParse(product.reviews) ?? 0.0,
                                  ),
                                );
                              },
                            ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Our ',
                                      style: GoogleFonts.mochiyPopOne(
                                        textStyle: const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xff634A3F),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'Bestsellers',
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
                                  'Don`t wait. The time will never be just right.',
                                  style: TextStyle(
                                    fontFamily: 'AvenirLTStd',
                                    fontSize: 12,
                                    color: Color(0xff777777),
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              '25 Days 23:54:59',
                              style: TextStyle(
                                fontFamily: 'AvenirLTStd',
                                fontSize: 12,
                                color: Color(0xff634A3F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Bestsellers(),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 155,
                          width: screenWidth,
                          child: Image.asset(
                            'assets/banner5.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Explore ',
                                    style: GoogleFonts.mochiyPopOne(
                                      textStyle: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xff634A3F),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Cakes',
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
                                'Don`t wait. The time will never be just right.',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 12,
                                  color: Color(0xff777777),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        OnlyCakesCard(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// catogries Product

class CatogProduct extends StatelessWidget {
  final int index;
  final String name;
  final String category;
  final String image;
  final String price;
  final double rating;

  const CatogProduct({
    super.key,
    required this.index,
    required this.category,
    required this.name,
    required this.image,
    required this.price,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<HomeProvider>(context);
    final products = productProvider.products;
    final product = products.firstWhere(
      (p) => p.name == name,
      orElse: () => products[0],
    );

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Productscreen(product: product, selectedIndex: 0),
          ),
        );
      },
      child: SizedBox(
        width: 170,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 140,
              width: 170,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.memory(base64Decode(image), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              category,
              style: TextStyle(
                fontFamily: 'AvenirLTStd',
                fontSize: 14,
                color: Color(0xff777777),
              ),
            ),
            const SizedBox(height: 5),
            Flexible(
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: 'AvenirLTStd',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff634A3F),
                ),
              ),
            ),
            const SizedBox(height: 5),
            RatingBar.builder(
              itemSize: 20,
              initialRating: rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemBuilder:
                  (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) {
                print(rating);
              },
            ),
            const SizedBox(height: 5),
            Text(
              '₹ $price',
              style: GoogleFonts.mochiyPopOne(
                textStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xff634A3F),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
