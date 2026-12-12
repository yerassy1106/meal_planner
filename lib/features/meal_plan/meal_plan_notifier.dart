import 'package:flutter/foundation.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';

class MealPlanNotifier extends ChangeNotifier {
  MealPlanNotifier(this._repository);

  final MealPlanRepository _repository;

  bool _loading = true;
  ApiException? _error;
  List<MealPlanEntry> _items = [];

  bool get loading => _loading;
  ApiException? get error => _error;
  List<MealPlanEntry> get items => _items;

  /// Обычная загрузка: на весь экран большой спиннер.
  Future<void> load() => _fetch(spinner: true);

  /// Потянули список вниз: спиннер рисует RefreshIndicator, список остаётся.
  Future<void> refresh() => _fetch(spinner: false);

  Future<void> _fetch({required bool spinner}) async {
    if (spinner) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _items = await _repository.getAll();
      _error = null;
    } on ApiException catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  void _dropLocally(String id) {
    _items = _items.where((e) => e.id != id).toList();
    notifyListeners();
  }

  Future<ApiException?> toggleDone(MealPlanEntry entry) {
    return edit(entry.copyWith(done: !entry.done));
  }

  /// Список меняется только после ответа сервера.
  /// 404: записи на сервере уже нет, цель достигнута: убираем и у себя.
  Future<ApiException?> remove(MealPlanEntry entry) async {
    try {
      await _repository.delete(entry.id);
      _dropLocally(entry.id);
      return null;
    } on NotFoundException {
      _dropLocally(entry.id);
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<ApiException?> add(MealPlanEntry entry) async {
    try {
      final created = await _repository.create(entry);
      _items = [..._items, created];
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  /// 404: запись удалили в другом месте. Убираем её из списка
  /// и возвращаем ошибку, чтобы экран сказал «gone, go back».
  Future<ApiException?> edit(MealPlanEntry entry) async {
    try {
      final updated = await _repository.update(entry);
      _items = [
        for (final e in _items) e.id == updated.id ? updated : e,
      ];
      notifyListeners();
      return null;
    } on NotFoundException catch (e) {
      _dropLocally(entry.id);
      return e;
    } on ApiException catch (e) {
      return e;
    }
  }
}