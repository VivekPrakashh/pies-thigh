import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:piesnthighs/model/catog_model.dart';

class CatogService {
  Future<List<CatogModel>> getAll() async {
    final response = await http.get(
      Uri.parse('https://prajnabyparth.com/api/categories-list/'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      // If the root is a single CatogModel
      return [CatogModel.fromJson(json)];
    } else {
      throw Exception('Failed to load categories');
    }
  }
}
