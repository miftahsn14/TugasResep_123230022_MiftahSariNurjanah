import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal_detail.dart';

class FavoriteDatabase {
  static const String _boxName = 'favorites';

  // Inisialisasi Hive dan membuka box
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MealDetailAdapter());
    await Hive.openBox<MealDetail>(_boxName);
  }

  // dapat fav box
  static Box<MealDetail> _getBox() {
    return Hive.box<MealDetail>(_boxName);
  }

  // tambah ke favorit
  static Future<void> addFavorite(MealDetail meal) async {
    final box = _getBox();
    await box.put(meal.idMeal, meal);
  }

  // Remove dari favorit
  static Future<void> removeFavorite(String mealId) async {
    final box = _getBox();
    await box.delete(mealId);
  }

  // Cek apakah makanan adalah favorit
  static bool isFavorite(String mealId) {
    final box = _getBox();
    return box.containsKey(mealId);
  }

  // dapatkan semua favorit
  static List<MealDetail> getAllFavorites() {
    final box = _getBox();
    return box.values.toList();
  }

  // daparkan favorit berdasarkan id
  static MealDetail? getFavorite(String mealId) {
    final box = _getBox();
    return box.get(mealId);
  }

  // hapus semua favorit
  static Future<void> clearAll() async {
    final box = _getBox();
    await box.clear();
  }
}