import 'package:flutter/material.dart';

class CaloriePage extends StatefulWidget {
  final String foodName;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final double quantity;

  const CaloriePage({
    super.key,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.quantity,
  });

  @override
  State<CaloriePage> createState() => _CaloriePageState();
}

class _CaloriePageState extends State<CaloriePage> {
  late double totalCalories;
  late double totalProtein;
  late double totalFat;
  late double totalCarbs;

  @override
  void initState() {
    super.initState();
    totalCalories = widget.calories;
    totalProtein = widget.protein;
    totalFat = widget.fat;
    totalCarbs = widget.carbs;
  }

  @override
  Widget build(BuildContext context) {
    // Macro percentages
    double proteinPercent = totalCalories == 0 ? 0 : (totalProtein * 4 / totalCalories) * 100;
    double fatPercent = totalCalories == 0 ? 0 : (totalFat * 9 / totalCalories) * 100;
    double carbPercent = totalCalories == 0 ? 0 : (totalCarbs * 4 / totalCalories) * 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Calorie Tracker"),
        backgroundColor: Colors.lime,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.grey[100],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.foodName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Total Calories: ${totalCalories.toStringAsFixed(1)} kcal",
              style: const TextStyle(fontSize: 20, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Macro info cards
            _macroCard("Carbs", carbPercent, Colors.blue, totalCarbs),
            _macroCard("Protein", proteinPercent, Colors.green, totalProtein),
            _macroCard("Fat", fatPercent, Colors.red, totalFat),
          ],
        ),
      ),
    );
  }

  Widget _macroCard(String label, double percent, Color color, double grams) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$label: ${grams.toStringAsFixed(1)} g",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Contribution: ${percent.toStringAsFixed(1)}%",
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percent.clamp(0.0, 100.0) / 100,
                minHeight: 14,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
