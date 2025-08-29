import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/cards/bestseller.dart';
import 'package:piesnthighs/cards/cakes.dart';
import 'package:piesnthighs/cards/pastry.dart';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/providers/search_provider.dart';
import 'package:piesnthighs/screens/productscreen.dart';
import 'package:piesnthighs/cards/drawer.dart';
import 'package:piesnthighs/shimmer/homeshimmer.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Home extends StatefulWidget {
  Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<ScaffoldState> _globalKey = GlobalKey<ScaffoldState>();
  final GlobalKey searchFieldKey = GlobalKey();
  OverlayEntry? overlayEntry;

  TextEditingController searchController = TextEditingController();

  List<Product> searchResults = [];

  bool isLoading = false;

  void performSearch(String query) async {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    await searchProvider.search(
      query,
    ); // This sets results and loading in provider

    _showSearchOverlay(); // Show results overlay
  }

  void _showSearchOverlay() {
    _removeOverlay();

    final renderBox =
        searchFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final position = renderBox.localToGlobal(Offset.zero);
    final productProvider = Provider.of<HomeProvider>(context, listen: false);
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);

    if (searchProvider.searchResults.isEmpty) return;

    overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            left: position.dx,
            top: position.dy + renderBox.size.height + 8,
            width: renderBox.size.width,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 250),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    searchProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: searchProvider.searchResults.length,
                          itemBuilder: (context, index) {
                            final product = searchProvider.searchResults[index];
                            return ListTile(
                              title: Text(product.name),
                              onTap: () {
                                _removeOverlay();

                                final matchingProduct = productProvider.products
                                    .firstWhere(
                                      (p) => p.id == product.id,
                                      orElse: () => product,
                                    );

                                if (matchingProduct.productImages.isEmpty ||
                                    matchingProduct.description.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Product data incomplete"),
                                    ),
                                  );
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => Productscreen(
                                          product: matchingProduct,
                                          selectedIndex: 0,
                                        ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
              ),
            ),
          ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Overlay.of(context).insert(overlayEntry!);
    });
  }

  void _removeOverlay() {
    overlayEntry?.remove();
    overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final searchprovider = Provider.of<SearchProvider>(context);
    final homeProvider = Provider.of<HomeProvider>(context);

    // Trigger data load only if products are not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeProvider.products.isEmpty && !homeProvider.isLoading) {
        homeProvider.loadHomeData();
      }
    });

    // final List<String> reelUrls = [
    //   'https://www.instagram.com/reel/DJdlwx9BKmz/',
    //   // 'https://www.instagram.com/reel/REEL_ID_2/',
    //   // add more URLs
    // ];
    return SafeArea(
      child: Scaffold(
        key: _globalKey,
        drawer: const CustomDrawer(),
        body: GestureDetector(
          onTap: () {
            // Dismiss keyboard
            FocusScope.of(context).unfocus();

            // Optional: hide search results
            setState(() {
              _removeOverlay();
            });
          },
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            physics: const ScrollPhysics(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: 20,
                    bottom: 10,
                    left: 20,
                    right: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(child: Image.asset('assets/logo.png.png')),
                      SizedBox(width: screenWidth * 0.03),
                      SizedBox(
                        height: 40,
                        width: screenWidth * 0.65,
                        child: TextField(
                          key: searchFieldKey,
                          controller: searchController,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                          onChanged: (query) async {
                            if (query.isEmpty) {
                              _removeOverlay();
                              return;
                            }

                            await searchprovider.search(query);
                            _showSearchOverlay();
                          },

                          // if (value.isEmpty) {
                          //   _removeOverlay();
                          //   return;
                          // }
                          // performSearch(value);
                          decoration: InputDecoration(
                            hintText: 'Search',
                            suffixIcon: Icon(
                              Icons.search_rounded,
                              color: Colors.grey.shade700,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade200,
                            contentPadding: const EdgeInsets.all(10),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                width: 1,
                                color: Colors.grey,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: screenWidth * 0.03),
                      GestureDetector(
                        onTap: () {
                          _globalKey.currentState!.openDrawer();
                        },
                        child: Icon(
                          Icons.menu,
                          color: Color(0xff634A3F),
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                Consumer<HomeProvider>(
                  builder: (context, provider, child) {
                    final banners = provider.banners;

                    if (banners.isEmpty) {
                      return const Center(child: CarouselShimmer());
                    }

                    return CarouselSlider(
                      options: CarouselOptions(
                        height: 155,
                        viewportFraction: 1.0,
                        autoPlay: true,
                      ),
                      items:
                          banners.map((banner) {
                            return Builder(
                              builder: (BuildContext context) {
                                return SizedBox(
                                  width: MediaQuery.of(context).size.width,
                                  child: Image.memory(
                                    base64Decode(banner.image),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Center(
                                              child: Text('Image error'),
                                            ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: [
                        Container(
                          height: 50,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 0.3,
                              color: const Color(0xffEEEEEE),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/Cakelogo.png',
                                height: 35,
                                width: 35,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(width: 5),
                              const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Design To',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                  Text(
                                    'Meet Your Need',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 50,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 0.3,
                              color: const Color(0xffEEEEEE),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/food.png',
                                height: 35,
                                width: 35,
                                fit: BoxFit.cover,
                              ),
                              const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Organic Nourishing',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                  Text(
                                    'Clean Food',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 50,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 0.3,
                              color: const Color(0xffEEEEEE),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/Cookie.png',
                                height: 35,
                                width: 35,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(width: 5),
                              const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Actually tasty. ',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                  Text(
                                    'Undeniably delicious',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 50,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 0.3,
                              color: const Color(0xffEEEEEE),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/Pie.png',
                                height: 35,
                                width: 35,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(width: 5),
                              const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Freshly Baked & ',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                  Text(
                                    'Ready Fast!',
                                    style: TextStyle(
                                      fontFamily: 'AvenirLTStd',
                                      fontSize: 12,
                                      color: Color(0xff634A3F),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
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
                        'Products ',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            color: Color(0xffD17829),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Ourproduct(),
                ),

                // Image.asset(product.imagePath, height: 100),
                // Text(product.name),
                // Text(product.title),
                // Text("₹ ${product.price}"),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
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
                ),
                const SizedBox(height: 15),

                Bestsellers(), //Bestseller
                const SizedBox(height: 20),
                Consumer<HomeProvider>(
                  builder: (context, provider, child) {
                    final ads = provider.adsList;

                    if (provider.isLoading) {
                      return const Center(child: CarouselShimmer());
                    }

                    if (ads.isEmpty) {
                      return const Center(child: Text("No products found"));
                    }

                    return CarouselSlider(
                      options: CarouselOptions(
                        height: 150,
                        viewportFraction: 1.0,
                        autoPlay: true,
                      ),
                      items:
                          ads.map((ad) {
                            return GestureDetector(
                              onTap: () async {
                                final url = Uri.parse(ad.link);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                child: Image.memory(
                                  base64Decode(ad.image),
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          const Center(
                                            child: Text("Image Error"),
                                          ),
                                ),
                              ),
                            );
                          }).toList(),
                    );
                  },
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        height: 155,
                        width: screenWidth * .45,
                        child: Image.asset('assets/banner3.png'),
                      ),
                      SizedBox(
                        height: 155,
                        width: screenWidth * .45,
                        child: Image.asset('assets/banner4.png'),
                      ),
                    ],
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
                            'Pastries',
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
                OnlyPastryCard(),
                const SizedBox(height: 20),
                SizedBox(
                  height: 155,
                  width: screenWidth,
                  child: Image.asset('assets/banner5.png', fit: BoxFit.cover),
                ),
                // SizedBox(height: 20),
                // SizedBox(
                //   height:
                //       450 *
                //       reelUrls.length
                //           .toDouble(), // Adjust based on your widget height
                //   child: ListView.builder(
                //     physics:
                //         const NeverScrollableScrollPhysics(), // to avoid nested scrolling
                //     itemCount: reelUrls.length,
                //     itemBuilder: (context, index) {
                //       return InstagramReelWidget(reelUrl: reelUrls[index]);
                //     },
                //   ),
                // ),
                const SizedBox(height: 20),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: [
                        Container(
                          height: 105,
                          width: 150,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 1,
                              color: const Color(0xffEEEEEE),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                child: Icon(
                                  Icons.local_shipping_outlined,
                                  size: 40,
                                  color: Color(0xff634A3F),
                                ),
                                // child: Image.asset(
                                //   'assets/shipping.png',
                                //   height: 30,
                                //   width: 30,
                                //   fit: BoxFit.cover,
                                // ),
                              ),
                              Text(
                                'Free Shipping',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff634A3F),
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Get your order delivered fresh and on time, every time.',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff777777),
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 105,
                          width: 150,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 1,
                              color: const Color(0xffEEEEEE),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                child: Icon(
                                  Icons.grass_outlined,
                                  size: 40,
                                  color: Color(0xff634A3F),
                                ),
                                // child: Image.asset(
                                //   'assets/Grain.png',
                                //   height: 30,
                                //   width: 30,
                                //   fit: BoxFit.cover,
                                // ),
                              ),
                              Text(
                                'High-Quality Ingredients',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff634A3F),
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'We use only the finest ingredients to ensure freshness and great taste.',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff777777),
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 105,
                          width: 150,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xffFFFFFF),
                            border: Border.all(
                              width: 1,
                              color: const Color(0xffEEEEEE),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                child: Icon(
                                  Icons.fastfood_outlined,
                                  size: 40,
                                  color: Color(0xff634A3F),
                                ),
                                // child: Image.asset(
                                //   'assets/Vector.png',
                                //   height: 30,
                                //   width: 30,
                                //   fit: BoxFit.cover,
                                // ),
                              ),
                              Text(
                                'Unlimited Customization',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff634A3F),
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Customize your order',
                                style: TextStyle(
                                  fontFamily: 'AvenirLTStd',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff777777),
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   child: Row(
                //     children: [
                //       Text(
                //         'Trending ',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xff634A3F),
                //           ),
                //         ),
                //       ),
                //       Text(
                //         'Cakes',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xffD17829),
                //           ),
                //         ),
                //       ),
                //       const Spacer(),
                //       const Icon(
                //         Icons.arrow_forward_ios,
                //         size: 20,
                //         color: Color(0xff634A3F),
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 15),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/arrivals.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 10),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/cakes.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 20),
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   child: Row(
                //     children: [
                //       Text(
                //         'Top ',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xff634A3F),
                //           ),
                //         ),
                //       ),
                //       Text(
                //         'Rated',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xffD17829),
                //           ),
                //         ),
                //       ),
                //       const Spacer(),
                //       const Icon(
                //         Icons.arrow_forward_ios,
                //         size: 20,
                //         color: Color(0xff634A3F),
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 15),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/arrivals.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 10),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/cakes.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 20),
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   child: Row(
                //     children: [
                //       Text(
                //         'Top ',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xff634A3F),
                //           ),
                //         ),
                //       ),
                //       Text(
                //         'Selling',
                //         style: GoogleFonts.mochiyPopOne(
                //           textStyle: const TextStyle(
                //             fontSize: 16,
                //             color: Color(0xffD17829),
                //           ),
                //         ),
                //       ),
                //       const Spacer(),
                //       const Icon(
                //         Icons.arrow_forward_ios,
                //         size: 20,
                //         color: Color(0xff634A3F),
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 15),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/arrivals.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 10),
                // Container(
                //   height: 70,
                //   width: screenWidth,
                //   padding: const EdgeInsets.symmetric(horizontal: 15),
                //   decoration: BoxDecoration(
                //     border: Border.all(width: 1, color: const Color(0xffEEEEEE)),
                //     borderRadius: BorderRadius.circular(10),
                //     color: const Color(0xffFFFFFF),
                //   ),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 70,
                //         width: 70,
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //         ),
                //         child: ClipRRect(
                //           borderRadius: const BorderRadiusDirectional.only(
                //             bottomStart: Radius.circular(10),
                //             topStart: Radius.circular(10),
                //           ),
                //           child: Image.asset(
                //             'assets/cakes.png',
                //             fit: BoxFit.cover,
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 10),
                //       Column(
                //         mainAxisAlignment: MainAxisAlignment.spaceAround,
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           const Flexible(
                //             child: Text(
                //               'TRIPLE CHOCOLATE MOUSSE CAKE',
                //               style: TextStyle(
                //                 fontFamily: 'AvenirLTStd',
                //                 fontSize: 14,
                //                 fontWeight: FontWeight.w600,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //           const Text(
                //             'Cake',
                //             style: TextStyle(
                //               fontFamily: 'AvenirLTStd',
                //               fontSize: 14,
                //               color: Color(0xff777777),
                //             ),
                //           ),
                //           Text(
                //             '₹ 250.00',
                //             style: GoogleFonts.mochiyPopOne(
                //               textStyle: const TextStyle(
                //                 fontSize: 12,
                //                 color: Color(0xff634A3F),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ],
                //   ),
                // ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// OUR PRODUCT UI

class Ourproduct extends StatelessWidget {
  const Ourproduct({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<HomeProvider>(context);

    if (productProvider.isLoading) {
      return const Center(child: ProductShimmer());
    }

    final products = productProvider.products;

    if (products.isEmpty) {
      return const Center(child: Text("No products found"));
    }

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
        final product = products[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => Productscreen(product: product, selectedIndex: 0),
              ),
            );
          },
          child: SizedBox(
            width: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 105,
                  width: 120,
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
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff634A3F),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                RatingBar.builder(
                  itemSize: 18,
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
        );
      },
    );
  }
}
