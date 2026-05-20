import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // mendapatkan makanan berdasarkan kategori
  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/filter.php?c=$category'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = (data['meals'] as List?)
                ?.map((meal) => Meal.fromJson(meal))
                .toList() ??
            [];
        return meals;
      } else {
        throw Exception('Failed to load meals');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // mendapatkan makanan berdasarkan huruf pertama
  Future<List<Meal>> getMealsByFirstLetter(String letter) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/search.php?f=$letter'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = (data['meals'] as List?)
                ?.map((meal) => Meal.fromJson(meal))
                .toList() ??
            [];
        return meals;
      } else {
        throw Exception('Failed to load meals');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // mengambil detail makanan berdasarkan id
  Future<MealDetail?> getMealDetail(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$id'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          return MealDetail.fromJson(data['meals'][0]);
        }
        return null;
      } else {
        throw Exception('Failed to load meal detail');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // cari pakai nama
  Future<List<Meal>> searchMeals(String query) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/search.php?s=$query'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = (data['meals'] as List?)
                ?.map((meal) => Meal.fromJson(meal))
                .toList() ??
            [];
        return meals;
      } else {
        throw Exception('Failed to search meals');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}