import 'package:material_ui/material_ui.dart';

import '../models/breakfast_meal.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_emoji_badge.dart';

class WeeklyPlannerScreen extends StatelessWidget {
  const WeeklyPlannerScreen({
    super.key,
    required this.meals,
    required this.schedule,
    required this.selectedDayIndex,
    required this.onSelectDay,
    required this.onAssignMeal,
    required this.onClearDay,
    required this.onTogglePrepared,
    required this.onUpdateReminder,
    required this.onEditMeal,
    required this.onDeleteMeal,
    required this.onOpenAddScreen,
  });

  final List<BreakfastMeal> meals;
  final List<DayScheduleEntry> schedule;
  final int selectedDayIndex;
  final ValueChanged<int> onSelectDay;
  final void Function(int dayIndex, String mealId) onAssignMeal;
  final ValueChanged<int> onClearDay;
  final ValueChanged<int> onTogglePrepared;
  final void Function(int dayIndex, String reminderTime) onUpdateReminder;
  final ValueChanged<BreakfastMeal> onEditMeal;
  final ValueChanged<String> onDeleteMeal;
  final VoidCallback onOpenAddScreen;

  BreakfastMeal? _findMeal(String? id) {
    if (id == null) return null;
    for (final meal in meals) {
      if (meal.id == id) return meal;
    }
    return null;
  }

  void _showMealPicker(BuildContext context, int dayIndex) {
    final dayName = schedule[dayIndex].day;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Assign for $dayName',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          onOpenAddScreen();
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: meals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final meal = meals[index];
                        final isAssigned = schedule[dayIndex].mealId == meal.id;
                        return Card(
                          color: isAssigned ? AppTheme.softMint : null,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            leading: MealEmojiBadge(
                              emoji: meal.emoji,
                              backgroundColor: meal.accentColor,
                            ),
                            title: Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${meal.prepTimeMinutes} min · ${meal.calories} kcal · ${meal.category}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 20),
                                  tooltip: 'Edit meal',
                                  onPressed: () {
                                    Navigator.pop(context);
                                    onEditMeal(meal);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  tooltip: 'Delete meal',
                                  onPressed: () {
                                    Navigator.pop(context);
                                    onDeleteMeal(meal.id);
                                  },
                                ),
                              ],
                            ),
                            onTap: () {
                              onAssignMeal(dayIndex, meal.id);
                              Navigator.pop(context);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickReminder(BuildContext context, int dayIndex) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null && context.mounted) {
      onUpdateReminder(dayIndex, picked.format(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly Planner',
                            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Plan all 7 days of healthy mornings',
                            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: onOpenAddScreen,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Meal'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Horizontal Day Selector
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: schedule.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final entry = schedule[index];
                      final isSelected = index == selectedDayIndex;
                      return ChoiceChip(
                        label: Text(entry.shortDay),
                        selected: isSelected,
                        onSelected: (_) => onSelectDay(index),
                        selectedColor: AppTheme.primaryGreen,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : colorScheme.onSurface,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Full 7-day schedule list
                ...List.generate(schedule.length, (index) {
                  final entry = schedule[index];
                  final meal = _findMeal(entry.mealId);
                  final isSelected = index == selectedDayIndex;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      color: isSelected ? AppTheme.softMint.withValues(alpha: 0.7) : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryGreen : const Color(0xFFE5ECE3),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => onSelectDay(index),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  entry.day,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? AppTheme.primaryGreen : null,
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () => _pickReminder(context, index),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.alarm_rounded, size: 15, color: Color(0xFFB45309)),
                                        const SizedBox(width: 4),
                                        Text(
                                          entry.reminderTime,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFB45309),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (meal == null)
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'No breakfast assigned yet',
                                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _showMealPicker(context, index),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Assign'),
                                  ),
                                ],
                              )
                            else
                              Row(
                                children: [
                                  MealEmojiBadge(
                                    emoji: meal.emoji,
                                    backgroundColor: meal.accentColor,
                                    size: 52,
                                    fontSize: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          meal.name,
                                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${meal.prepTimeMinutes} min · ${meal.calories} kcal · ${meal.proteinGrams}g P',
                                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => onTogglePrepared(index),
                                    tooltip: entry.isPrepared ? 'Mark pending' : 'Mark prepared',
                                    icon: Icon(
                                      entry.isPrepared
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: entry.isPrepared ? AppTheme.primaryGreen : colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            if (meal != null) ...[
                              if (isSelected) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'Category: ${meal.category} · Carbs ${meal.carbsGrams}g · Fat ${meal.fatGrams}g',
                                  style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: meal.ingredients
                                      .map(
                                        (item) => Chip(
                                          label: Text(item, style: const TextStyle(fontSize: 11)),
                                          visualDensity: VisualDensity.compact,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () => onClearDay(index),
                                    child: const Text('Remove'),
                                  ),
                                  const SizedBox(width: 4),
                                  FilledButton.tonal(
                                    onPressed: () => _showMealPicker(context, index),
                                    child: const Text('Change'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    ),
                  );
                }),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
