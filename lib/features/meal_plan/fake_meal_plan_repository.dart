import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';

class FakeMealPlanRepository implements MealPlanRepository {
  FakeMealPlanRepository({this.shouldFail = false, this.isEmpty = false})
      : _items = isEmpty
            ? []
            : [
                MealPlanEntry(
                  id: '1',
                  recipeId: '1',
                  recipeName: 'Chicken Handi',
                  day: DateTime.now(),
                  mealType: 'Dinner',
                  servings: 2,
                  done: false,
                  note: 'Buy chicken',
                ),
                MealPlanEntry(
                  id: '2',
                  recipeId: '3',
                  recipeName: 'Pasta Carbonara',
                  day: DateTime.now(),
                  mealType: 'Lunch',
                  servings: 1,
                  done: true,
                ),
              ];

  final bool shouldFail;
  final bool isEmpty;
  final List<MealPlanEntry> _items;
  int _nextId = 100;

  Future<void> _pause() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (shouldFail) throw const ServerException('Fake server error');
  }

  @override
  Future<List<MealPlanEntry>> getAll() async {
    await _pause();
    return List.of(_items);
  }

  @override
  Future<MealPlanEntry> getById(String id) async {
    await _pause();
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) throw const NotFoundException();
    return _items[index];
  }

  @override
  Future<MealPlanEntry> create(MealPlanEntry entry) async {
    await _pause();
    final created = entry.copyWith(id: '${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<MealPlanEntry> update(MealPlanEntry entry) async {
    await _pause();
    final index = _items.indexWhere((e) => e.id == entry.id);
    if (index == -1) throw const NotFoundException();
    _items[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _pause();
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    if (_items.length == before) throw const NotFoundException();
  }
}