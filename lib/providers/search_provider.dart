import 'package:flutter/material.dart';
import 'package:piesnthighs/model/product_model.dart';
import 'package:piesnthighs/services/search_api.dart';

class SearchProvider with ChangeNotifier {
  final SearchService _api = SearchService();

  List<Product> _searchResults = [];
  List<Product> get searchResults => _searchResults;

  bool isLoading = false;
  String? error;

  Future<void> search(String query) async {
    isLoading = true;
    notifyListeners();

    try {
      _searchResults = await SearchService.searchProducts(query);
      error = null;
    } catch (e) {
      error = e.toString();
      _searchResults = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
