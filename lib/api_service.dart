import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

class ApiService {
  static const _base = 'https://fakestoreapi.com';
  static const _timeout = Duration(seconds: 10);

  Future<List<Product>> fetchAllProducts() async {
    final res =
        await http.get(Uri.parse('$_base/products')).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('fakestoreapi returned ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<List<String>> fetchCategories() async {
    final res = await http
        .get(Uri.parse('$_base/products/categories'))
        .timeout(_timeout);
    return List<String>.from(jsonDecode(res.body));
  }
}
