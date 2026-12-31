import 'package:material_ui/material_ui.dart';

import '../models/breakfast_meal.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_emoji_badge.dart';

class BreakfastTrackerScreen extends StatefulWidget {
  const BreakfastTrackerScreen({
    super.key,
    required this.meals,
    required this.schedule,
    required this.onTogglePrepared,
    required this.onToggleFavorite,
  });

  final List<BreakfastMeal> meals;
  final List<DayScheduleEntry> schedule;
  final ValueChanged<int> onTogglePrepared;
  final ValueChanged<String> onToggleFavorite;

  @override
  State<BreakfastTrackerScreen> createState() => _BreakfastTrackerScreenState();
}

class _BreakfastTrackerScreenState extends State<BreakfastTrackerScreen> {
  // 0 = All, 1 = Prepared, 2 = Pending
  int _filter = 0;

  BreakfastMeal? _findMeal(String? id) {
    if (id == null) return null;
    for (final meal in widget.meals) {
      if (meal.id == id) return meal;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final plannedEntries = widget.schedule.where((e) => e.mealId != null).toList();
    final preparedEntries = plannedEntries.where((e) => e.isPrepared).toList();
    final pendingEntries = plannedEntries.where((e) => !e.isPrepared).toList();
    final progress = plannedEntries.isEmpty ? 0.0 : preparedEntries.length / plannedEntries.length;

    int totalCaloriesPrepared = 0;
    int totalProteinPrepared = 0;
    for (final entry in preparedEntries) {
      final meal = _findMeal(entry.mealId);
      if (meal != null) {
        totalCaloriesPrepared += meal.calories;
        totalProteinPrepared += meal.proteinGrams;
      }
    }

    final favoriteMeals = widget.meals.where((m) => m.isFavorite).toList();

    final visibleIndices = <int>[];
    for (var i = 0; i < widget.schedule.length; i++) {
      final entry = widget.schedule[i];
      if (entry.mealId == null) continue;
      if (_filter == 1 && !entry.isPrepared) continue;
      if (_filter == 2 && entry.isPrepared) continue;
      visibleIndices.add(i);
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Text(
            'Breakfast Tracker',
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            'Compare prepared vs pending meals this week',
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),

          // Progress Ring Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 9,
                          backgroundColor: const Color(0xFFE5ECE3),
                          valueColor: const AlwaysStoppedAnimation(AppTheme.primaryGreen),
                          strokeCap: StrokeCap.round,
                        ),
                        Center(
                          child: Text(
                            '${(progress * 100).round()}%',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${preparedEntries.length} of ${plannedEntries.length} Prepared',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${pendingEntries.length} meals pending this week',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _MiniPill(label: '$totalCaloriesPrepared kcal', color: AppTheme.primaryGreen),
                            _MiniPill(label: '${totalProteinPrepared}g protein', color: const Color(0xFFB45309)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Filter Chips
          Row(
            children: [
              _FilterChipButton(
                label: 'All (${plannedEntries.length})',
                selected: _filter == 0,
                onTap: () => setState(() => _filter = 0),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'Prepared (${preparedEntries.length})',
                selected: _filter == 1,
                onTap: () => setState(() => _filter = 1),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'Pending (${pendingEntries.length})',
                selected: _filter == 2,
                onTap: () => setState(() => _filter = 2),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_filter == 0) ...[
            // Separate Prepared Section
            Text(
              'Prepared Meals (${preparedEntries.length})',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            if (preparedEntries.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No prepared meals yet.',
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            else
              ...widget.schedule.asMap().entries.where((e) => e.value.mealId != null && e.value.isPrepared).map((mapEntry) {
                final dayIndex = mapEntry.key;
                final entry = mapEntry.value;
                final meal = _findMeal(entry.mealId)!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: MealEmojiBadge(
                        emoji: meal.emoji,
                        backgroundColor: meal.accentColor,
                      ),
                      title: Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${entry.day} · ${meal.calories} kcal · ${meal.prepTimeMinutes} min'),
                      trailing: FilledButton.tonalIcon(
                        onPressed: () => widget.onTogglePrepared(dayIndex),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.softMint,
                          foregroundColor: AppTheme.primaryGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        icon: const Icon(Icons.check_circle_rounded, size: 16),
                        label: const Text('Done'),
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),

            // Separate Pending Section
            Text(
              'Pending Meals (${pendingEntries.length})',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            if (pendingEntries.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No pending meals — great work!',
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            else
              ...widget.schedule.asMap().entries.where((e) => e.value.mealId != null && !e.value.isPrepared).map((mapEntry) {
                final dayIndex = mapEntry.key;
                final entry = mapEntry.value;
                final meal = _findMeal(entry.mealId)!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: MealEmojiBadge(
                        emoji: meal.emoji,
                        backgroundColor: meal.accentColor,
                      ),
                      title: Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${entry.day} · ${meal.calories} kcal · ${meal.prepTimeMinutes} min'),
                      trailing: FilledButton.tonalIcon(
                        onPressed: () => widget.onTogglePrepared(dayIndex),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.softOrangeTint,
                          foregroundColor: const Color(0xFFB45309),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        icon: const Icon(Icons.schedule_rounded, size: 16),
                        label: const Text('Mark Prepared'),
                      ),
                    ),
                  ),
                );
              }),
          ] else if (visibleIndices.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    _filter == 1 ? 'No prepared meals yet.' : 'No pending meals — great work!',
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
            )
          else
            ...visibleIndices.map((dayIndex) {
              final entry = widget.schedule[dayIndex];
              final meal = _findMeal(entry.mealId)!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: MealEmojiBadge(
                      emoji: meal.emoji,
                      backgroundColor: meal.accentColor,
                    ),
                    title: Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${entry.day} · ${meal.calories} kcal · ${meal.prepTimeMinutes} min',
                    ),
                    trailing: FilledButton.tonalIcon(
                      onPressed: () => widget.onTogglePrepared(dayIndex),
                      style: FilledButton.styleFrom(
                        backgroundColor: entry.isPrepared ? AppTheme.softMint : const Color(0xFFFFF3CD),
                        foregroundColor: entry.isPrepared ? AppTheme.primaryGreen : const Color(0xFFB45309),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(
                        entry.isPrepared ? Icons.check_circle_rounded : Icons.schedule_rounded,
                        size: 16,
                      ),
                      label: Text(entry.isPrepared ? 'Done' : 'Pending'),
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 18),
          Text(
            'Favorite Breakfasts',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (favoriteMeals.isEmpty)
            Text(
              'Tap the heart icon on any breakfast to save favorites.',
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            )
          else
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favoriteMeals.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final meal = favoriteMeals[index];
                  return Container(
                    width: 155,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: meal.accentColor.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(meal.emoji, style: const TextStyle(fontSize: 24)),
                            InkWell(
                              onTap: () => widget.onToggleFavorite(meal.id),
                              child: const Icon(Icons.favorite_rounded, color: Color(0xFFE53935), size: 20),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            Text(
                              '${meal.calories} kcal · ${meal.prepTimeMinutes}m',
                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ChoiceChip(
        label: Text(label, overflow: TextOverflow.ellipsis),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppTheme.primaryGreen,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : null,
        ),
        showCheckmark: false,
      ),
    );
  }
}
