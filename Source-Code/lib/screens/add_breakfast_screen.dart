import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/breakfast_meal.dart';
import '../theme/app_theme.dart';

class AddBreakfastScreen extends StatefulWidget {
  const AddBreakfastScreen({
    super.key,
    this.editingMeal,
    required this.onSaveMeal,
    required this.onCancelEdit,
  });

  final BreakfastMeal? editingMeal;
  final void Function(BreakfastMeal meal, int? assignDayIndex) onSaveMeal;
  final VoidCallback onCancelEdit;

  @override
  State<AddBreakfastScreen> createState() => _AddBreakfastScreenState();
}

class _AddBreakfastScreenState extends State<AddBreakfastScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _prepCtrl = TextEditingController(text: '10');
  final _calCtrl = TextEditingController(text: '350');
  final _proteinCtrl = TextEditingController(text: '15');
  final _carbsCtrl = TextEditingController(text: '40');
  final _fatCtrl = TextEditingController(text: '12');
  final _ingredientCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  String _selectedCategory = kBreakfastCategories.first;
  int _selectedPresetIndex = 0;
  bool _isFavorite = false;
  int? _assignDayIndex;
  String _reminderTime = '08:00 AM';
  List<String> _ingredients = ['Oats', 'Banana', 'Milk'];
  String? _pickedImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickFromGallery() async {
    final file = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        _pickedImagePath = file.path;
        _imageUrlCtrl.text = file.path;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEditingMeal(widget.editingMeal);
  }

  @override
  void didUpdateWidget(covariant AddBreakfastScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editingMeal?.id != widget.editingMeal?.id) {
      _loadEditingMeal(widget.editingMeal);
    }
  }

  void _loadEditingMeal(BreakfastMeal? meal) {
    if (meal == null) return;
    _nameCtrl.text = meal.name;
    _descCtrl.text = meal.description;
    _prepCtrl.text = meal.prepTimeMinutes.toString();
    _calCtrl.text = meal.calories.toString();
    _proteinCtrl.text = meal.proteinGrams.toString();
    _carbsCtrl.text = meal.carbsGrams.toString();
    _fatCtrl.text = meal.fatGrams.toString();
    _imageUrlCtrl.text = meal.imageUrl;
    _selectedCategory = meal.category;
    _isFavorite = meal.isFavorite;
    _reminderTime = meal.reminderTime;
    _ingredients = List<String>.from(meal.ingredients);
    final idx = kVisualPresets.indexWhere((p) => p['emoji'] == meal.emoji);
    _selectedPresetIndex = idx >= 0 ? idx : 0;
    _assignDayIndex = null;
  }

  void _resetForm() {
    _nameCtrl.clear();
    _descCtrl.clear();
    _prepCtrl.text = '10';
    _calCtrl.text = '350';
    _proteinCtrl.text = '15';
    _carbsCtrl.text = '40';
    _fatCtrl.text = '12';
    _ingredientCtrl.clear();
    _imageUrlCtrl.clear();
    setState(() {
      _selectedCategory = kBreakfastCategories.first;
      _selectedPresetIndex = 0;
      _isFavorite = false;
      _assignDayIndex = null;
      _reminderTime = '08:00 AM';
      _ingredients = ['Oats', 'Banana', 'Milk'];
      _pickedImagePath = null;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _prepCtrl.dispose();
    _calCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _ingredientCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final text = _ingredientCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _ingredients.add(text);
      _ingredientCtrl.clear();
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked.format(context));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final preset = kVisualPresets[_selectedPresetIndex];
    final meal = BreakfastMeal(
      id: widget.editingMeal?.id ?? 'm_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      category: _selectedCategory,
      prepTimeMinutes: int.tryParse(_prepCtrl.text.trim()) ?? 10,
      calories: int.tryParse(_calCtrl.text.trim()) ?? 300,
      proteinGrams: int.tryParse(_proteinCtrl.text.trim()) ?? 10,
      carbsGrams: int.tryParse(_carbsCtrl.text.trim()) ?? 35,
      fatGrams: int.tryParse(_fatCtrl.text.trim()) ?? 10,
      ingredients: _ingredients.isEmpty ? ['Custom ingredients'] : List<String>.from(_ingredients),
      emoji: preset['emoji']! as String,
      accentColor: preset['color']! as Color,
      imageUrl: _imageUrlCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      isFavorite: _isFavorite,
      reminderTime: _reminderTime,
    );

    widget.onSaveMeal(meal, _assignDayIndex);
    if (widget.editingMeal == null) {
      _resetForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editingMeal != null;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? 'Edit Breakfast' : 'Add Breakfast',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Include image, ingredients, prep time & nutrition',
                      style: textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                if (isEditing)
                  TextButton(
                    onPressed: () {
                      _resetForm();
                      widget.onCancelEdit();
                    },
                    child: const Text('Cancel'),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // Image Preview & Gallery Picker
            Text('Breakfast Image / Icon', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: kVisualPresets[_selectedPresetIndex]['color']! as Color,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2DDD3)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_pickedImagePath != null)
                    kIsWeb
                        ? Image.network(_pickedImagePath!, fit: BoxFit.cover)
                        : Image.file(File(_pickedImagePath!), fit: BoxFit.cover)
                  else
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            kVisualPresets[_selectedPresetIndex]['emoji']! as String,
                            style: const TextStyle(fontSize: 48),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap below to pick a photo from gallery',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  if (_pickedImagePath != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton.filledTonal(
                        onPressed: () => setState(() {
                          _pickedImagePath = null;
                          _imageUrlCtrl.clear();
                        }),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: 'Remove photo',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(_pickedImagePath == null ? 'Choose from Gallery' : 'Change Gallery Photo'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kVisualPresets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final preset = kVisualPresets[index];
                  final selected = index == _selectedPresetIndex;
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedPresetIndex = index),
                    child: Container(
                      width: 68,
                      decoration: BoxDecoration(
                        color: preset['color']! as Color,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? AppTheme.primaryGreen : Colors.transparent,
                          width: 2.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(preset['emoji']! as String, style: const TextStyle(fontSize: 28)),
                          Text(
                            preset['label']! as String,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlCtrl,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                hintText: 'https://example.com/breakfast.jpg',
                prefixIcon: Icon(Icons.image_outlined),
              ),
            ),
            const SizedBox(height: 14),

            // Name
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Breakfast Name *',
                hintText: 'e.g., Almond Berry Smoothie Bowl',
                prefixIcon: Icon(Icons.restaurant_rounded),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a breakfast name' : null,
            ),
            const SizedBox(height: 14),

            // Description
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Short note about this breakfast...',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 14),

            // Category & Prep Time
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: kBreakfastCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _prepCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prep (min) *',
                      prefixIcon: Icon(Icons.timer_outlined, size: 18),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter valid min';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Nutrition Details
            Text('Estimated Nutrition', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _calCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Calories *'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter valid kcal';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _proteinCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Protein (g)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _carbsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Carbs (g)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _fatCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Fat (g)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _NutritionPreviewCard(
                  label: 'Calories',
                  value: '${_calCtrl.text.trim().isEmpty ? '0' : _calCtrl.text.trim()} kcal',
                  color: AppTheme.sageGreen,
                  bgColor: AppTheme.softSage,
                ),
                const SizedBox(width: 8),
                _NutritionPreviewCard(
                  label: 'Protein',
                  value: '${_proteinCtrl.text.trim().isEmpty ? '0' : _proteinCtrl.text.trim()}g',
                  color: const Color(0xFFB45309),
                  bgColor: AppTheme.softOrangeTint,
                ),
                const SizedBox(width: 8),
                _NutritionPreviewCard(
                  label: 'Carbs',
                  value: '${_carbsCtrl.text.trim().isEmpty ? '0' : _carbsCtrl.text.trim()}g',
                  color: const Color(0xFF4F6D7A),
                  bgColor: const Color(0xFFE7EFF2),
                ),
                const SizedBox(width: 8),
                _NutritionPreviewCard(
                  label: 'Fat',
                  value: '${_fatCtrl.text.trim().isEmpty ? '0' : _fatCtrl.text.trim()}g',
                  color: const Color(0xFF8C5A3C),
                  bgColor: const Color(0xFFF6EBE3),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Ingredients
            Text('Ingredients', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ingredientCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Add an ingredient...',
                    ),
                    onSubmitted: (_) => _addIngredient(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addIngredient,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _ingredients
                  .map(
                    (item) => InputChip(
                      label: Text(item),
                      onDeleted: () => setState(() => _ingredients.remove(item)),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),

            // Reminder & Favorite
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _isFavorite,
                    onChanged: (v) => setState(() => _isFavorite = v),
                    title: const Text('Save to Favorites', style: TextStyle(fontWeight: FontWeight.w600)),
                    secondary: const Icon(Icons.favorite_rounded, color: Color(0xFFE53935)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.alarm_rounded, color: Color(0xFFB45309)),
                    title: const Text('Preparation Reminder', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Text(_reminderTime, style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: _pickReminderTime,
                  ),
                ],
              ),
            ),
            if (!isEditing) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<int?>(
                initialValue: _assignDayIndex,
                decoration: const InputDecoration(
                  labelText: 'Assign to Day (optional)',
                  prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                ),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('Save to library only')),
                  ...List.generate(
                    kWeekDays.length,
                    (i) => DropdownMenuItem<int?>(value: i, child: Text(kWeekDays[i])),
                  ),
                ],
                onChanged: (v) => setState(() => _assignDayIndex = v),
              ),
            ],
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: Icon(isEditing ? Icons.save_rounded : Icons.add_task_rounded),
                label: Text(
                  isEditing ? 'Save Changes' : 'Save Breakfast Meal',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionPreviewCard extends StatelessWidget {
  const _NutritionPreviewCard({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.mutedSageText),
            ),
          ],
        ),
      ),
    );
  }
}
