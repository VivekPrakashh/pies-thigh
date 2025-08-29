import 'package:flutter/material.dart';
import 'package:piesnthighs/model/catog_model.dart';
import 'package:piesnthighs/services/catog_api.dart';

class CatogProvider extends ChangeNotifier {
  final _service = CatogService();
  bool isLoading = false;
  List<CatogModel> _categories = [];
  List<CatogModel> get categories => _categories;

  Future<void> getAllCatog() async {
    if (_categories.isNotEmpty) return; // Prevent re-fetching
    isLoading = true;
    notifyListeners();

    final response = await _service.getAll();

    _categories = response;
    isLoading = false;
    notifyListeners();
  }
}
