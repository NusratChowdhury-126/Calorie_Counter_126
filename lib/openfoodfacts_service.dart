import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenFoodFactsService {
  Future<Map<String, double>?> fetchFood(String name) async {
    final url = Uri.parse(
      'https://world.openfoodfacts.org/cgi/search.pl?search_terms=$name&search_simple=1&action=process&json=1',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['products'] != null && data['products'].isNotEmpty) {
        final product = data['products'][0];
        final nutrients = product['nutriments'] ?? {};
        return {
          "calories": (nutrients['energy-kcal_100g'] ?? 0).toDouble(),
          "protein": (nutrients['proteins_100g'] ?? 0).toDouble(),
          "fat": (nutrients['fat_100g'] ?? 0).toDouble(),
          "carbs": (nutrients['carbohydrates_100g'] ?? 0).toDouble(),
        };
      }
    }
    return null; // Food not found
  }
}
