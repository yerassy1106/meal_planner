import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';

abstract interface class MealPlanRepository {
  Future<List<MealPlanEntry>> getAll();
  Future<MealPlanEntry> getById(String id);
  Future<MealPlanEntry> create(MealPlanEntry entry);
  Future<MealPlanEntry> update(MealPlanEntry entry);
  Future<void> delete(String id);
}