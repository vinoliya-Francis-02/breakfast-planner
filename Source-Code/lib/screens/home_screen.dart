import 'package:material_ui/material_ui.dart';

import '../models/breakfast_meal.dart';
import '../theme/app_theme.dart';
import '../widgets/macro_badge.dart';
import '../widgets/meal_emoji_badge.dart';
import '../widgets/status_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.meals,
    required this.schedule,
    required this.todayIndex,
    required this.onTogglePrepared,
    required this.onToggleFavorite,
    required this.onNavigate,
    required this.onSelectDayInPlanner,
  });

  final List<BreakfastMeal> meals;
  final List<DayScheduleEntry> schedule;
  final int todayIndex;
  final void Function(int dayIndex) onTogglePrepared;
  final void Function(String mealId) onToggleFavorite;
  final void Function(int tabIndex) onNavigate;
  final void Function(int dayIndex) onSelectDayInPlanner;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  String _formattedToday() {
    final now = DateTime.now();
    final weekday = _weekdays[now.weekday - 1];
    final month = _months[now.month - 1];
    return '$weekday, $month ${now.day}';
  }

  BreakfastMeal? _findMeal(String? id) {
    if (id == null) return null;
    for (final meal in meals) {
      if (meal.id == id) return meal;
    }
    return null;
  }

  void _showMealDetails(BuildContext context, BreakfastMeal meal, String reminderTime) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MealEmojiBadge(
                    emoji: meal.emoji,
                    backgroundColor: meal.accentColor,
                    size: 64,
                    fontSize: 34,
                    borderRadius: 18,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meal.name, style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${meal.category} · ${meal.prepTimeMinutes} min · ⏰ $reminderTime',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Nutrition Summary', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _DetailStat(label: 'Calories', value: '${meal.calories} kcal')),
                  const SizedBox(width: 8),
                  Expanded(child: _DetailStat(label: 'Protein', value: '${meal.proteinGrams}g')),
                  const SizedBox(width: 8),
                  Expanded(child: _DetailStat(label: 'Carbs', value: '${meal.carbsGrams}g')),
                  const SizedBox(width: 8),
                  Expanded(child: _DetailStat(label: 'Fat', value: '${meal.fatGrams}g')),
                ],
              ),
              const SizedBox(height: 18),
              Text('Ingredients', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: meal.ingredients
                    .map((item) => Chip(label: Text(item)))
                    .toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final todayEntry = schedule[todayIndex];
    final todayMeal = _findMeal(todayEntry.mealId);

    final preparedCount = schedule.where((e) => e.mealId != null && e.isPrepared).length;
    final plannedCount = schedule.where((e) => e.mealId != null).length;
    final pendingCount = (plannedCount - preparedCount).clamp(0, 7);
    final progress = plannedCount == 0 ? 0.0 : preparedCount / plannedCount;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good Morning ☀️',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Smart Breakfast Planner',
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 13, color: AppTheme.sageGreen),
                              const SizedBox(width: 5),
                              Text(
                                _formattedToday(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppTheme.sageGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => onNavigate(2),
                      icon: const Icon(Icons.add_rounded),
                      tooltip: 'Add Breakfast',
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Today's Breakfast Hero Card
                _TodayBreakfastCard(
                  dayLabel: 'Today · ${todayEntry.day}',
                  meal: todayMeal,
                  isPrepared: todayEntry.isPrepared,
                  reminderTime: todayEntry.reminderTime,
                  onTogglePrepared: () => onTogglePrepared(todayIndex),
                  onToggleFavorite: todayMeal == null ? null : () => onToggleFavorite(todayMeal.id),
                  onAssignMeal: () => onSelectDayInPlanner(todayIndex),
                  onViewDetails: todayMeal == null
                      ? null
                      : () => _showMealDetails(context, todayMeal, todayEntry.reminderTime),
                ),
                const SizedBox(height: 20),

                // Preparation Status Row
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => onNavigate(3),
                        child: StatusTile(
                          label: 'Prepared',
                          value: '$preparedCount / $plannedCount',
                          icon: Icons.check_circle_rounded,
                          color: AppTheme.primaryGreen,
                          bgColor: AppTheme.softMint,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => onNavigate(3),
                        child: StatusTile(
                          label: 'Pending',
                          value: '$pendingCount meals',
                          icon: Icons.schedule_rounded,
                          color: const Color(0xFFB45309),
                          bgColor: const Color(0xFFFFF3CD),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Progress bar card
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onNavigate(3),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Weekly Prep Progress',
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: colorScheme.surfaceContainerHighest,
                            valueColor: const AlwaysStoppedAnimation(AppTheme.primaryGreen),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          preparedCount == plannedCount && plannedCount > 0
                              ? 'Great job! All breakfasts for the week are ready.'
                              : 'Stay consistent — mark each breakfast once prepared.',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
                const SizedBox(height: 22),

                // Weekly Overview Strip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Weekly Overview',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      onPressed: () => onNavigate(1),
                      child: const Text('Open Planner'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 108,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: schedule.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final entry = schedule[index];
                      final meal = _findMeal(entry.mealId);
                      final isToday = index == todayIndex;
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => onSelectDayInPlanner(index),
                        child: Container(
                          width: 78,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                          decoration: BoxDecoration(
                            color: isToday ? AppTheme.primaryGreen : colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isToday ? AppTheme.primaryGreen : const Color(0xFFE2E9E0),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.shortDay,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isToday ? Colors.white : colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                meal?.emoji ?? '➕',
                                style: const TextStyle(fontSize: 26),
                              ),
                              Icon(
                                meal == null
                                    ? Icons.remove_circle_outline
                                    : entry.isPrepared
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color: isToday
                                    ? Colors.white
                                    : entry.isPrepared
                                        ? AppTheme.primaryGreen
                                        : colorScheme.outline,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),

                // Quick Actions
                Text(
                  'Quick Actions',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigate(1),
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: const Text('Plan Week'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => onNavigate(3),
                        icon: const Icon(Icons.track_changes_rounded),
                        label: const Text('View Tracker'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayBreakfastCard extends StatelessWidget {
  const _TodayBreakfastCard({
    required this.dayLabel,
    required this.meal,
    required this.isPrepared,
    required this.reminderTime,
    required this.onTogglePrepared,
    required this.onToggleFavorite,
    required this.onAssignMeal,
    required this.onViewDetails,
  });

  final String dayLabel;
  final BreakfastMeal? meal;
  final bool isPrepared;
  final String reminderTime;
  final VoidCallback onTogglePrepared;
  final VoidCallback? onToggleFavorite;
  final VoidCallback onAssignMeal;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (meal == null) {
      return Card(
        color: AppTheme.softMint,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayLabel,
                style: textTheme.labelLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'No breakfast planned yet',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Assign a nutritious breakfast option to stay on track this morning.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onAssignMeal,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Choose Breakfast'),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  dayLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(
                  meal!.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: meal!.isFavorite ? const Color(0xFFFFD54F) : Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MealEmojiBadge(
                emoji: meal!.emoji,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                size: 66,
                fontSize: 36,
                borderRadius: 18,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal!.name,
                      style: textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${meal!.category} · ${meal!.prepTimeMinutes} min · ⏰ $reminderTime',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              MacroBadge(label: 'Cal', value: '${meal!.calories}'),
              const SizedBox(width: 8),
              MacroBadge(label: 'Protein', value: '${meal!.proteinGrams}g'),
              const SizedBox(width: 8),
              MacroBadge(label: 'Carbs', value: '${meal!.carbsGrams}g'),
              const SizedBox(width: 8),
              MacroBadge(label: 'Fat', value: '${meal!.fatGrams}g'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewDetails,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('View Details', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onTogglePrepared,
                  style: FilledButton.styleFrom(
                    backgroundColor: isPrepared ? Colors.white : const Color(0xFFFFD54F),
                    foregroundColor: isPrepared ? AppTheme.primaryGreen : const Color(0xFF3E2723),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: Icon(isPrepared ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                  label: Text(
                    isPrepared ? 'Prepared' : 'Mark Prepared',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppTheme.softSage,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppTheme.sageGreen,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.mutedSageText),
          ),
        ],
      ),
    );
  }
}
