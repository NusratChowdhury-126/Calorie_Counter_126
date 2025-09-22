import 'package:flutter/material.dart';
import 'food_service.dart';
import 'food_input_page.dart';

class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key});

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  final FoodService foodService = FoodService();
  List<Map<String, dynamic>> foods = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFoods();
  }

  Future<void> fetchFoods() async {
    setState(() => isLoading = true);
    try {
      foods = await foodService.getFoods();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching foods: $e')),
      );
    }
    setState(() => isLoading = false);
  }

  Future<void> deleteFood(int id) async {
    try {
      await foodService.deleteFood(id);
      await fetchFoods();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food List'),
        backgroundColor: Colors.lime,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: foods.length,
        itemBuilder: (context, index) {
          final food = foods[index];
          return Card(
            child: ListTile(
              title: Text(food['name']),
              subtitle: Text(
                  'Category: ${food['category']} | Calories: ${food['calories']}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FoodInputPage(
                            category: food['category'],
                            food: food,
                            onSaved: fetchFoods,
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteFood(food['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.lime,
        child: const Icon(Icons.add),
        onPressed: () {
          // For adding a new food, ask user to pick a category (optional)
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FoodInputPage(
                category: 'Unknown', // default category if not selected
                onSaved: fetchFoods,
              ),
            ),
          );
        },
      ),
    );
  }
}
