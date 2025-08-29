import 'package:flutter/material.dart';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/services/search_api.dart';
import 'package:provider/provider.dart';
import 'productscreen.dart';

class SearchScreen extends StatefulWidget {
  final String query;
  const SearchScreen({super.key, required this.query});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  TextEditingController searchController = TextEditingController();
  List<Product> searchResults = [];
  bool isLoading = false;

  void performSearch(String query) async {
    setState(() {
      isLoading = true;
    });

    final results = await SearchService.searchProducts(query);

    setState(() {
      searchResults = results;
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    performSearch(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    // final productProvider = Provider.of<HomeProvider>(context);
    // final products = productProvider.products;
    // final product = products.firstWhere(
    //   (p) => p.name == name,
    //   orElse: () => products[0],
    // );
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: performSearch,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
          ),
        ),
        backgroundColor: const Color(0xffD17829),
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : searchResults.isEmpty
              ? const Center(child: Text("No products found"))
              : ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final product = searchResults[index];
                  return ListTile(
                    title: Text(product.name),
                    // subtitle: Text('₹ ${product.servingSizes.first.price}'),
                    onTap: () {
                      final productProvider = Provider.of<HomeProvider>(
                        context,
                        listen: false,
                      );
                      final fullProductList = productProvider.products;

                      // Try to match by ID to get the full product
                      final fullProduct = fullProductList.firstWhere(
                        (p) => p.id == searchResults[index].id,
                        orElse: () => searchResults[index],
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => Productscreen(
                                product: fullProduct,
                                selectedIndex: 0,
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
    );
  }
}
