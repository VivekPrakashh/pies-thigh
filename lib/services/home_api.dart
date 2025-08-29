import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/ads_model.dart';
import 'package:piesnthighs/model/banner_model.dart';
import 'package:piesnthighs/model/product_model.dart';

class HomeApiService {
  Future<ProductModel> getProduct(int page) async {
    final response = await http.get(
      Uri.parse(
        "https://prajnabyparth.com/api/products-list/?page=$page&pageSize=40",
      ),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ProductModel.fromJson(json);
    } else {
      throw Exception("Failed to load products");
    }
  }

  Future<BannerListModel> getBanners() async {
    final url = Uri.parse(
      "https://prajnabyparth.com/api/banner-list/",
    ); // Adjust if needed

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return BannerListModel.fromJson(jsonData);
    } else {
      throw Exception("Failed to load banners");
    }
  }

  Future<AdsListModel> getAdsList() async {
    final url = Uri.parse(
      "https://prajnabyparth.com/api/ads-list/?page=1&pageSize=10",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return AdsListModel.fromJson(jsonData);
    } else {
      throw Exception("Failed to load ads");
    }
  }
}
