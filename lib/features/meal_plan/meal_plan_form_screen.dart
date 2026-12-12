import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/ui/error_messages.dart';
import 'package:meal_planner/core/ui/format_date.dart';
import 'package:meal_planner/core/ui/gone_dialog.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:provider/provider.dart';

class MealPlanFormScreen extends StatefulWidget {
  const MealPlanFormScreen({
    super.key,
    this.entry,
    this.recipeId,
    this.recipeName,
  });

  /// null: создаём новую запись. Не null: редактируем эту.
  final MealPlanEntry? entry;

  /// Если открыли с экрана рецепта: id и название этого рецепта.
  final String? recipeId;
  final String? recipeName;

  @override
  State<MealPlanFormScreen> createState() => _MealPlanFormScreenState();
}

class _MealPlanFormScreenState extends State<MealPlanFormScreen> {
  static const _mealTypes = ['Breakfast', 'Lunch', 'Dinner'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dayController;
  late final TextEditingController _servingsController;
  late final TextEditingController _noteController;
  late DateTime _day;
  late String _mealType;
  bool _saving = false;
  bool _dirty = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final now = DateTime.now();
    _day = entry?.day ?? DateTime(now.year, now.month, now.day);
    _mealType = entry?.mealType ?? _mealTypes[1];
    _nameController = TextEditingController(
      text: entry?.recipeName ?? widget.recipeName ?? '',
    );
    _dayController = TextEditingController(text: formatDate(_day));
    _servingsController =
        TextEditingController(text: '${entry?.servings ?? 1}');
    _noteController = TextEditingController(text: entry?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dayController.dispose();
    _servingsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _unfocus(PointerDownEvent event) {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a dish name';
    return null;
  }

  String? _validateServings(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return 'Enter a number';
    if (number < 1 || number > 20) return 'From 1 to 20';
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _day = picked;
      _dayController.text = formatDate(picked);
      _dirty = true;
    });
  }

  MealPlanEntry _buildEntry() {
    final old = widget.entry;
    final note = _noteController.text.trim();
    return MealPlanEntry(
      id: old?.id ?? '',
      recipeId: old?.recipeId ?? widget.recipeId ?? '',
      recipeName: _nameController.text.trim(),
      day: _day,
      mealType: _mealType,
      servings: int.parse(_servingsController.text.trim()),
      done: old?.done ?? false,
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _save() async {
    // ! безопасен: форма построена, когда нажимается кнопка Save.
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = context.read<MealPlanNotifier>();
    final entry = _buildEntry();
    final ApiException? error =
        _isEditing ? await notifier.edit(entry) : await notifier.add(entry);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, entry);
      return;
    }
    setState(() => _saving = false);
    if (error is NotFoundException) {
      // 404: запись удалили, сохранять некуда. Говорим и уходим назад.
      await showGoneDialog(context);
      if (mounted) Navigator.pop(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(messageFor(error))),
    );
  }

  Future<void> _askBeforeLeaving() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  List<Widget> _buildFields() {
    const gap = SizedBox(height: 16);
    return [
      TextFormField(
        controller: _nameController,
        validator: _validateName,
        textInputAction: TextInputAction.next,
        onTapOutside: _unfocus,
        decoration: const InputDecoration(
          labelText: 'Dish name',
          border: OutlineInputBorder(),
        ),
      ),
      gap,
      TextFormField(
        controller: _dayController,
        readOnly: true,
        onTap: _pickDate,
        decoration: const InputDecoration(
          labelText: 'Day',
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today),
        ),
      ),
      gap,
      DropdownButtonFormField<String>(
        initialValue: _mealType,
        decoration: const InputDecoration(
          labelText: 'Meal',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final type in _mealTypes)
            DropdownMenuItem(value: type, child: Text(type)),
        ],
        onChanged: (selected) {
          if (selected != null) setState(() => _mealType = selected);
        },
      ),
      gap,
      TextFormField(
        controller: _servingsController,
        validator: _validateServings,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: _unfocus,
        decoration: const InputDecoration(
          labelText: 'Servings',
          border: OutlineInputBorder(),
        ),
      ),
      gap,
      TextFormField(
        controller: _noteController,
        maxLines: 2,
        textInputAction: TextInputAction.done,
        onTapOutside: _unfocus,
        decoration: const InputDecoration(
          labelText: 'Note (optional)',
          border: OutlineInputBorder(),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_askBeforeLeaving());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit entry' : 'Add to plan'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._buildFields(),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}