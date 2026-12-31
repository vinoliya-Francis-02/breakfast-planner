import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('SmartBreakfastApp renders home screen', (tester) async {
    await tester.pumpWidget(const SmartBreakfastApp());

    expect(find.text('Smart Breakfast Planner'), findsOneWidget);
    expect(find.text('Weekly Prep Progress'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Tracker'), findsOneWidget);
  });
}
