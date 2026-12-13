import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // Endpoint demo REST API. Ganti dengan endpoint katalog Sweetcakes milik sendiri
  // jika API produk usaha sudah tersedia.
  static const String endpoint = 'https://dummyjson.com/products?limit=30';

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(endpoint)).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Server mengembalikan status ${response.statusCode}');
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rows = decoded['products'] as List<dynamic>? ?? [];
    return rows.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
  }
}
