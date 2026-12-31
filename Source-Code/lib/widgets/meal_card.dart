import 'package:material_ui/material_ui.dart';

import '../models/breakfast_meal.dart';
import 'meal_emoji_badge.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.backgroundColor,
  });

  final BreakfastMeal meal;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: MealEmojiBadge(
          emoji: meal.emoji,
          backgroundColor: meal.accentColor,
        ),
        title: Text(
          meal.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle ?? '${meal.prepTimeMinutes} min · ${meal.calories} kcal · ${meal.category}',
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
