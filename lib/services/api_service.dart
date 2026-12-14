import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  static Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$_base/$path'));
    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување (${response.statusCode})');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list.map((e) => Category.fromJson(e)).toList();
  }

  static Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php?c=${Uri.encodeQueryComponent(category)}');
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e)).toList();
  }

  /// Пребарува по име, па ги остава само јадењата од избраната категорија.
  static Future<List<Meal>> searchMealsInCategory(
      String query, String category) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    final list = (data['meals'] as List?) ?? [];
    return list
        .where((e) => e['strCategory'] == category)
        .map((e) => Meal.fromJson(e))
        .toList();
  }

  static Future<MealDetail> getMealDetail(String id) async {
    final data = await _get('lookup.php?i=$id');
    final list = (data['meals'] as List?) ?? [];
    if (list.isEmpty) throw Exception('Рецептот не е пронајден');
    return MealDetail.fromJson(list.first);
  }

  static Future<MealDetail> getRandomMeal() async {
    final data = await _get('random.php');
    final list = (data['meals'] as List?) ?? [];
    if (list.isEmpty) throw Exception('Нема рандом рецепт');
    return MealDetail.fromJson(list.first);
  }
}
