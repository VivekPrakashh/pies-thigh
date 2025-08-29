import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductShimmer extends StatelessWidget {
  const ProductShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const ScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 6,
        mainAxisSpacing: 5,
        childAspectRatio: 0.55,
      ),
      itemCount: 9,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: SizedBox(
            width: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 105,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 5),
                Container(width: 60, height: 10, color: Colors.white),
                const SizedBox(height: 5),
                Container(width: 90, height: 10, color: Colors.white),
                const SizedBox(height: 5),
                Row(
                  children: List.generate(5, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Container(
                        width: 15,
                        height: 15,
                        color: Colors.white,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 5),
                Container(width: 60, height: 10, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}

class BestsellerShimmer extends StatelessWidget {
  const BestsellerShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 240,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 140,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        width: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(height: 12, width: 80, color: Colors.white),
                      const SizedBox(height: 5),
                      Container(height: 14, width: 100, color: Colors.white),
                      const SizedBox(height: 5),
                      Row(
                        children: List.generate(5, (i) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              width: 16,
                              height: 16,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 5),
                      Container(height: 10, width: 60, color: Colors.white),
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

class CakeShimmer extends StatelessWidget {
  const CakeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 240,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3, // show 3 shimmer items
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 140,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        width: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(height: 12, width: 60, color: Colors.white),
                      const SizedBox(height: 5),
                      Container(height: 14, width: 100, color: Colors.white),
                      const SizedBox(height: 5),
                      Row(
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.only(right: 2),
                            height: 18,
                            width: 18,
                            color: Colors.white,
                          );
                        }),
                      ),
                      const SizedBox(height: 5),
                      Container(height: 10, width: 70, color: Colors.white),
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

class PastryShimmer extends StatelessWidget {
  const PastryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 240,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3, // show 3 shimmer items
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 140,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image shimmer
                      Container(
                        height: 120,
                        width: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(height: 5),

                      // Category text shimmer
                      Container(height: 12, width: 60, color: Colors.white),
                      const SizedBox(height: 5),

                      // Name shimmer
                      Container(height: 14, width: 100, color: Colors.white),
                      const SizedBox(height: 5),

                      // Rating shimmer (5 star icons as boxes)
                      Row(
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.only(right: 2),
                            height: 18,
                            width: 18,
                            color: Colors.white,
                          );
                        }),
                      ),
                      const SizedBox(height: 5),

                      // Price shimmer
                      Container(height: 10, width: 70, color: Colors.white),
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

class CarouselShimmer extends StatelessWidget {
  const CarouselShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 155,
      width: double.infinity,
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(color: Colors.white),
      ),
    );
  }
}
