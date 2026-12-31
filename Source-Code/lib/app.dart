import 'package:material_ui/material_ui.dart';

import 'data/sample_meals.dart';
import 'models/breakfast_meal.dart';
import 'screens/add_breakfast_screen.dart';
import 'screens/breakfast_tracker_screen.dart';
import 'screens/home_screen.dart';
import 'screens/weekly_planner_screen.dart';
import 'theme/app_theme.dart';

class SmartBreakfastApp extends StatefulWidget {
  const SmartBreakfastApp({super.key});

  @override
  State<SmartBreakfastApp> createState() => _SmartBreakfastAppState();
}

class _SmartBreakfastAppState extends State<SmartBreakfastApp> {
  int _selectedIndex = 0;
  int _selectedDayIndex = 2; // Wednesday as default "Today"
  late final List<BreakfastMeal> _meals = createInitialMeals();
  late final List<DayScheduleEntry> _schedule = createInitialSchedule();
  BreakfastMeal? _editingMeal;

  void _togglePrepared(int dayIndex) {
    setState(() {
      _schedule[dayIndex].isPrepared = !_schedule[dayIndex].isPrepared;
    });
  }

  void _toggleFavorite(String mealId) {
    setState(() {
      for (final meal in _meals) {
        if (meal.id == mealId) {
          meal.isFavorite = !meal.isFavorite;
          break;
        }
      }
    });
  }

  void _assignMeal(int dayIndex, String mealId) {
    setState(() {
      _schedule[dayIndex].mealId = mealId;
      _schedule[dayIndex].isPrepared = false;
    });
  }

  void _clearDay(int dayIndex) {
    setState(() {
      _schedule[dayIndex].mealId = null;
      _schedule[dayIndex].isPrepared = false;
    });
  }

  void _updateReminder(int dayIndex, String reminderTime) {
    setState(() {
      _schedule[dayIndex].reminderTime = reminderTime;
    });
  }

  void _saveMeal(BreakfastMeal meal, int? assignDayIndex) {
    setState(() {
      final existingIndex = _meals.indexWhere((m) => m.id == meal.id);
      if (existingIndex >= 0) {
        _meals[existingIndex] = meal;
        _editingMeal = null;
        _selectedIndex = 1;
      } else {
        _meals.insert(0, meal);
        if (assignDayIndex != null) {
          _schedule[assignDayIndex].mealId = meal.id;
          _schedule[assignDayIndex].reminderTime = meal.reminderTime;
          _schedule[assignDayIndex].isPrepared = false;
          _selectedDayIndex = assignDayIndex;
        }
        _selectedIndex = assignDayIndex != null ? 1 : 0;
      }
    });
  }

  void _deleteMeal(String mealId) {
    setState(() {
      _meals.removeWhere((m) => m.id == mealId);
      for (final entry in _schedule) {
        if (entry.mealId == mealId) {
          entry.mealId = null;
          entry.isPrepared = false;
        }
      }
    });
  }

  void _startEditMeal(BreakfastMeal meal) {
    setState(() {
      _editingMeal = meal;
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        meals: _meals,
        schedule: _schedule,
        todayIndex: _selectedDayIndex,
        onTogglePrepared: _togglePrepared,
        onToggleFavorite: _toggleFavorite,
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onSelectDayInPlanner: (dayIndex) => setState(() {
          _selectedDayIndex = dayIndex;
          _selectedIndex = 1;
        }),
      ),
      WeeklyPlannerScreen(
        meals: _meals,
        schedule: _schedule,
        selectedDayIndex: _selectedDayIndex,
        onSelectDay: (dayIndex) => setState(() => _selectedDayIndex = dayIndex),
        onAssignMeal: _assignMeal,
        onClearDay: _clearDay,
        onTogglePrepared: _togglePrepared,
        onUpdateReminder: _updateReminder,
        onEditMeal: _startEditMeal,
        onDeleteMeal: _deleteMeal,
        onOpenAddScreen: () => setState(() {
          _editingMeal = null;
          _selectedIndex = 2;
        }),
      ),
      AddBreakfastScreen(
        editingMeal: _editingMeal,
        onSaveMeal: _saveMeal,
        onCancelEdit: () => setState(() {
          _editingMeal = null;
          _selectedIndex = 1;
        }),
      ),
      BreakfastTrackerScreen(
        meals: _meals,
        schedule: _schedule,
        onTogglePrepared: _togglePrepared,
        onToggleFavorite: _toggleFavorite,
      ),
    ];

    return MaterialApp(
      title: 'Smart Breakfast Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Planner',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.track_changes_outlined),
              selectedIcon: Icon(Icons.track_changes_rounded),
              label: 'Tracker',
            ),
          ],
        ),
      ),
    );
  }
}
