import 'package:dart_project/services/food_input_page.dart';
import 'package:flutter/material.dart';
import 'package:dart_project/services/food_service.dart';

void main() {
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FoodService foodService = FoodService();

  // Totals
  double totalCalories = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTodaysTotals();
  }

  Future<void> fetchTodaysTotals() async {
    setState(() {
      isLoading = true;
    });

    try {
      final foods = await foodService.getFoods();

      // Filter foods for today
      final today = DateTime.now();
      final todaysFoods = foods.where((food) {
        final createdAt = DateTime.parse(food['created_at']);
        return createdAt.year == today.year &&
            createdAt.month == today.month &&
            createdAt.day == today.day;
      }).toList();

      // Calculate totals
      double calories = 0;
      double protein = 0;
      double carbs = 0;
      double fat = 0;

      for (var food in todaysFoods) {
        calories += (food['calories'] as num).toDouble();
        protein += (food['protein'] as num).toDouble();
        carbs += (food['carbs'] as num).toDouble();
        fat += (food['fat'] as num).toDouble();
      }

      if (!mounted) return;
      setState(() {
        totalCalories = calories;
        totalProtein = protein;
        totalCarbs = carbs;
        totalFat = fat;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching totals: $e")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        "icon": Icons.eco,
        "title": "Fruits & Vegetables",
        "image": "assets/fruits.jpeg",
        "unit": "grams",
        "category": "Fruits & Vegetables"
      },
      {
        "icon": Icons.set_meal,
        "title": "Meats",
        "image": "assets/meats.jpeg",
        "unit": "grams",
        "category": "Meats"
      },
      {
        "icon": Icons.rice_bowl,
        "title": "Grains",
        "image": "assets/grains.jpeg",
        "unit": "grams",
        "category": "Grains"
      },
      {
        "icon": Icons.fastfood,
        "title": "Fast Food",
        "image": "assets/fastfood.jpeg",
        "unit": "grams",
        "category": "Fast Food"
      },
      {
        "icon": Icons.cake,
        "title": "Sweets & Desserts",
        "image": "assets/sweets.jpeg",
        "unit": "grams",
        "category": "Sweets & Desserts"
      },
      {
        "icon": Icons.local_drink,
        "title": "Drinks",
        "image": "assets/drinks.jpeg",
        "unit": "liters",
        "category": "Drinks"
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.lime,
        elevation: 0,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Circle calories summary
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.lime.shade300,
                            Colors.lime.shade600
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            totalCalories.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            "kcal",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Today's Total Intake",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Macros Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _macroBox(
                    "Protein", "${totalProtein.toStringAsFixed(1)}g", Icons.fitness_center),
                _macroBox("Fat", "${totalFat.toStringAsFixed(1)}g", Icons.local_pizza),
                _macroBox("Carbs", "${totalCarbs.toStringAsFixed(1)}g", Icons.rice_bowl),
              ],
            ),
            const SizedBox(height: 30),

            // Food Categories
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Food Categories",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.lime.shade700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                final it = items[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FoodInputPage(
                          category: it['category'] as String,
                          onSaved: fetchTodaysTotals, // <-- Trigger refresh after adding food
                        ),
                      ),
                    );
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    elevation: 3,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(it['image'] as String),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          color: Colors.black45,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(it['icon'] as IconData,
                                  color: Colors.white, size: 32),
                              const SizedBox(height: 6),
                              Text(
                                it['title'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Macro Box Widget
  Widget _macroBox(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Colors.lime.shade700, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
