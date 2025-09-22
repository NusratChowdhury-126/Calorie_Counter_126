import 'package:flutter/material.dart';
import 'package:dart_project/services/food_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'calorie_page.dart'; // Make sure you import your CaloriePage

class FoodInputPage extends StatefulWidget {
  final String category;
  final Map<String, dynamic>? food; // Optional for editing
  final VoidCallback? onSaved; // Optional callback after saving

  const FoodInputPage({
    super.key,
    required this.category,
    this.food,
    this.onSaved,
  });

  @override
  State<FoodInputPage> createState() => _FoodInputPageState();
}

class _FoodInputPageState extends State<FoodInputPage> {
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  final FoodService foodService = FoodService();
  bool isLoading = false;

  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fat = 0;

  @override
  void initState() {
    super.initState();
    if (widget.food != null) {
      _foodController.text = widget.food!['name'] ?? '';
      final q = widget.food!['quantity'];
      _quantityController.text = q != null ? q.toString() : '';
      calories = _toDouble(widget.food!['calories']);
      protein = _toDouble(widget.food!['protein']);
      carbs = _toDouble(widget.food!['carbs']);
      fat = _toDouble(widget.food!['fat']);
    }
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  Future<void> fetchAndSaveFood() async {
    final foodName = _foodController.text.trim();
    final quantityText = _quantityController.text.trim();

    if (foodName.isEmpty || quantityText.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter food and quantity")),
        );
      }
      return;
    }

    double quantity;
    try {
      quantity = double.parse(quantityText);
      if (quantity <= 0) throw Exception('Quantity must be > 0');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Quantity must be a valid number")),
        );
      }
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Fetch from OpenFoodFacts only if adding new food
      if (widget.food == null) {
        final response = await http.get(Uri.parse(
          'https://world.openfoodfacts.org/cgi/search.pl'
              '?search_terms=${Uri.encodeComponent(foodName)}'
              '&search_simple=1&action=process&json=1',
        ));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final products = data['products'];
          if (products != null && products.isNotEmpty) {
            final nutriments = products[0]['nutriments'] ?? {};

            calories = (nutriments['energy-kcal_100g'] ?? 0).toDouble();
            protein  = (nutriments['proteins_100g'] ?? 0).toDouble();
            carbs    = (nutriments['carbohydrates_100g'] ?? 0).toDouble();
            fat      = (nutriments['fat_100g'] ?? 0).toDouble();

            // Adjust by quantity
            calories = calories * quantity / 100;
            protein  = protein * quantity / 100;
            carbs    = carbs * quantity / 100;
            fat      = fat * quantity / 100;
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Food not found in OpenFoodFacts")),
              );
            }
            return;
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("API error: ${response.statusCode}")),
            );
          }
          return;
        }
      }

      // Save (update if editing)
      if (widget.food != null) {
        await foodService.updateFood(
          id: widget.food!['id'],
          name: foodName,
          category: widget.category,
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          quantity: quantity,
        );
      } else {
        await foodService.addFood(
          name: foodName,
          category: widget.category,
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          quantity: quantity,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Food saved successfully")),
        );

        widget.onSaved?.call();

        // Navigate to CaloriePage with calculated results
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CaloriePage(
              foodName: foodName,
              calories: calories.toDouble(),
              protein: protein,
              fat: fat,
              carbs: carbs,
              quantity: quantity,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _foodController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Food"),
        backgroundColor: Colors.lime,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _foodController,
              decoration: const InputDecoration(
                labelText: "Food Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity (grams)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: fetchAndSaveFood,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lime,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Add Food"),
            ),
          ],
        ),
      ),
    );
  }
}
