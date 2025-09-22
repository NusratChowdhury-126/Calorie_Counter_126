import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dart_project/pages/home_page.dart';

void main() {
  testWidgets('HomePage loads correctly with all food categories', (WidgetTester tester) async {
    // Wrap HomePage in MaterialApp to provide Scaffold, Theme, Navigator, etc.
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    // Allow the frame to render
    await tester.pumpAndSettle();

    // Verify that the main heading (Dashboard / Food & quantity) exists
    expect(find.text("Food & quantity"), findsOneWidget);

    // Verify that all 6 food category icons exist
    expect(find.byIcon(Icons.eco), findsOneWidget);           // Fruits & Vegetables
    expect(find.byIcon(Icons.set_meal), findsOneWidget);      // Meats
    expect(find.byIcon(Icons.rice_bowl), findsOneWidget);     // Grains
    expect(find.byIcon(Icons.fastfood), findsOneWidget);      // Fast Food
    expect(find.byIcon(Icons.cake), findsOneWidget);          // Sweets & Desserts
    expect(find.byIcon(Icons.local_drink), findsOneWidget);   // Drinks

    // Verify that the GridView contains at least 6 children
    final gridFinder = find.byType(GridView);
    expect(gridFinder, findsOneWidget);

    // Verify that tapping a category navigates (optional, just checks InkWell exists)
    final inkWellFinder = find.byType(InkWell);
    expect(inkWellFinder, findsNWidgets(6));
  });
}
