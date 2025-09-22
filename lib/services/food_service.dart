import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class FoodService {
  final String tableName = 'foods';

  // Add food
  Future<void> addFood({
    required String name,
    required String category,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
    required double quantity,
  }) async {
    try {
      await supabase.from(tableName).insert({
        'name': name,
        'category': category,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'quantity': quantity,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error adding food: $e');
    }
  }

  // Get all foods
  Future<List<Map<String, dynamic>>> getFoods() async {
    try {
      final data = await supabase.from(tableName).select();
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw Exception('Error fetching foods: $e');
    }
  }

  // Update food
  Future<void> updateFood({
    required int id,
    required String name,
    required String category,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
    required double quantity,
  }) async {
    try {
      await supabase.from(tableName).update({
        'name': name,
        'category': category,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'quantity': quantity,
      }).eq('id', id);
    } catch (e) {
      throw Exception('Error updating food: $e');
    }
  }

  // Delete food
  Future<void> deleteFood(int id) async {
    try {
      await supabase.from(tableName).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting food: $e');
    }
  }

  // Get today's totals (calories, protein, carbs, fat)
  Future<Map<String, double>> getTodaysTotals() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final data = await supabase
          .from(tableName)
          .select()
          .gte('created_at', startOfDay.toIso8601String())
          .lt('created_at', endOfDay.toIso8601String());

      double totalCalories = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFat = 0;

      for (final item in data) {
        totalCalories += (item['calories'] as num?)?.toDouble() ?? 0;
        totalProtein += (item['protein'] as num?)?.toDouble() ?? 0;
        totalCarbs += (item['carbs'] as num?)?.toDouble() ?? 0;
        totalFat += (item['fat'] as num?)?.toDouble() ?? 0;
      }

      return {
        'calories': totalCalories,
        'protein': totalProtein,
        'carbs': totalCarbs,
        'fat': totalFat,
      };
    } catch (e) {
      throw Exception('Error fetching today\'s totals: $e');
    }
  }
}
