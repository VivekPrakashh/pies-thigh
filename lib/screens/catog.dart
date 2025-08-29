import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/providers/catogprovider.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/screens/catog2.dart';
import 'package:piesnthighs/shimmer/catog_shimmer.dart';
import 'package:provider/provider.dart';

class Catog extends StatelessWidget {
  const Catog({super.key});

  @override
  Widget build(BuildContext context) {
    final catogProvider = Provider.of<CatogProvider>(context);

    if (catogProvider.isLoading) {
      return const Center(child: CatogShimmer());
    }

    final categories = catogProvider.categories;
    final mainCategories =
        categories.isNotEmpty ? categories[0].categories.mainCategories : [];

    if (mainCategories.isEmpty) {
      return const Center(child: Text("No products found"));
    }

    Uint8List decodeImage(String data) {
      return base64Decode(data);
    }

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            'Categories ',
            style: GoogleFonts.mochiyPopOne(
              textStyle: const TextStyle(
                fontSize: 20,
                color: Color(0xffD17829),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
                childAspectRatio: 1.1,
              ),
              itemCount: mainCategories.length,
              itemBuilder: (context, index) {
                final category = mainCategories[index];
                return GestureDetector(
                  onTap: () {
                    final selectedCategory = category.name;

                    // 1. Filter the products
                    Provider.of<HomeProvider>(
                      context,
                      listen: false,
                    ).filterProductsByCategory(selectedCategory);

                    // 2. Navigate to Catog2 screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Catog2(categoryName: selectedCategory),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      SizedBox(
                        height: 150,
                        width: 165,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Image.memory(
                            decodeImage(category.image),
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    Image.asset('assets/catog.png'),
                          ),
                        ),
                      ),
                      Text(
                        category.name,
                        maxLines: 1,
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 11,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
