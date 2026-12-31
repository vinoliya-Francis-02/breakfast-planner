import 'package:material_ui/material_ui.dart';

class BreakfastMeal {
  BreakfastMeal({
    required this.id,
    required this.name,
    required this.category,
    required this.prepTimeMinutes,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.ingredients,
    required this.emoji,
    required this.accentColor,
    this.imageUrl = '',
    this.description = '',
    this.isFavorite = false,
    this.reminderTime = '08:00 AM',
  });

  final String id;
  final String name;
  final String category;
  final int prepTimeMinutes;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final List<String> ingredients;
  final String emoji;
  final Color accentColor;
  final String imageUrl;
  final String description;
  bool isFavorite;
  String reminderTime;

  BreakfastMeal copyWith({
    String? id,
    String? name,
    String? category,
    int? prepTimeMinutes,
    int? calories,
    int? proteinGrams,
    int? carbsGrams,
    int? fatGrams,
    List<String>? ingredients,
    String? emoji,
    Color? accentColor,
    String? imageUrl,
    String? description,
    bool? isFavorite,
    String? reminderTime,
  }) {
    return BreakfastMeal(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      ingredients: ingredients ?? List<String>.from(this.ingredients),
      emoji: emoji ?? this.emoji,
      accentColor: accentColor ?? this.accentColor,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }
}

class DayScheduleEntry {
  DayScheduleEntry({
    required this.day,
    required this.shortDay,
    this.mealId,
    this.isPrepared = false,
    this.reminderTime = '08:00 AM',
  });

  final String day;
  final String shortDay;
  String? mealId;
  bool isPrepared;
  String reminderTime;
}

const List<String> kWeekDays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> kShortDays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> kBreakfastCategories = [
  'High Protein',
  'Quick & Easy',
  'Oats & Bowls',
  'Smoothies',
  'Savory',
  'Vegetarian',
];

const List<Map<String, Object>> kVisualPresets = [
  {'emoji': '🥑', 'label': 'Avocado', 'color': Color(0xFFDCEFD8)},
  {'emoji': '🥣', 'label': 'Bowl', 'color': Color(0xFFFFF0D9)},
  {'emoji': '🫐', 'label': 'Berries', 'color': Color(0xFFE8E2F8)},
  {'emoji': '🍳', 'label': 'Eggs', 'color': Color(0xFFFFF4C9)},
  {'emoji': '🥞', 'label': 'Pancakes', 'color': Color(0xFFFDE5D8)},
  {'emoji': '🥤', 'label': 'Smoothie', 'color': Color(0xFFDDF3F0)},
];
