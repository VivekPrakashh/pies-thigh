import 'package:flutter/material.dart';
import 'package:piesnthighs/model/ads_model.dart';
import 'package:piesnthighs/model/banner_model.dart';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/services/home_api.dart';

class HomeProvider extends ChangeNotifier {
  final _api = HomeApiService();

  List<Product> _products = []; // All products from API

  List<Product> _filteredProducts = []; // Filtered products for category view

  List<BannerData> _banners = []; // New banner list

  List<AdsData> _adsList = []; // New Ads list
  bool _isLoading = false;

  List<Product> get products => _products;
  List<Product> get filteredProducts => _filteredProducts;
  // Fetching Only Cakes
  List<Product> get cakesOnly =>
      _products
          .where((product) => product.category.name.toLowerCase() == "cakes")
          .toList();

  // Fetching Only Pastry
  List<Product> get pastryOnly =>
      _products
          .where((product) => product.category.name.toLowerCase() == "pastry")
          .toList();

  List<BannerData> get banners => _banners;

  List<AdsData> get adsList => _adsList;
  bool get isLoading => _isLoading;

  Future<void> loadHomeData() async {
    if (_products.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    int page = 1;
    bool hasMore = true;
    List<Product> allProducts = [];

    try {
      while (hasMore) {
        // Call API method with page number
        ProductModel response = await _api.getProduct(page);

        // Add fetched products to list
        allProducts.addAll(response.products.products);
        print("Total products loaded: ${_products.length}");
        print("Categories: ${_products.map((e) => e.category.name).toSet()}");

        // Check if there are more pages
        hasMore = page < response.totalPages;
        page++;
      }

      allProducts.shuffle(); // Optional

      _products = allProducts;
      _filteredProducts = _products;

      // Fetch banners
      BannerListModel bannerResponse = await _api.getBanners();
      _banners = bannerResponse.data;

      // Load ads
      AdsListModel adsResponse = await _api.getAdsList();
      _adsList = adsResponse.data;
    } catch (e) {
      print("Error loading home data: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterProductsByCategory(String categoryName) {
    _filteredProducts =
        _products.where((product) {
          final catName = product.category.name;
          return catName.toLowerCase() == categoryName.toLowerCase();
        }).toList();

    notifyListeners();
  }

  void clearFilter() {
    _filteredProducts = _products;
    notifyListeners();
  }
}
