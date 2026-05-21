import 'dart:convert';
import 'package:http/http.dart' as http;
import 'food_model.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // 1. Ambil daftar makanan sesuai Kategori Filter (Beef, Chicken, Pork)
  Future<List<FoodModel>> fetchFoodByCategory(String category) async {
    final response = await http.get(Uri.parse('$baseUrl/filter.php?c=$category'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> meals = data['meals'] ?? [];
      return meals.map((e) => FoodModel.fromJson(e)).toList(); // Output murni objek Class Model!
    }
    throw Exception('Gagal memuat data dari API makanan');
  }

  // 2. Ambil rincian detail makanan lengkap berdasarkan ID
  Future<Map<String, dynamic>> fetchFoodDetail(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$id'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'][0];
    }
    throw Exception('Gagal memuat rincian detail makanan');
  }
}