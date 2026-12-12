import 'package:flutter/material.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:meal_planner/features/profile/auth_notifier.dart';
import 'package:meal_planner/features/recipes/recipes_notifier.dart';
import 'package:meal_planner/features/today/today_notifier.dart';
import 'package:provider/provider.dart';

Widget hostApp({
  required Widget home,
  RecipesNotifier? recipes,
  MealPlanNotifier? plan,
  TodayNotifier? today,
  AuthNotifier? auth,
}) {
  return MultiProvider(
    providers: [
      if (recipes != null) ChangeNotifierProvider.value(value: recipes),
      if (plan != null) ChangeNotifierProvider.value(value: plan),
      if (today != null) ChangeNotifierProvider.value(value: today),
      if (auth != null) ChangeNotifierProvider.value(value: auth),
    ],
    child: MaterialApp(home: home),
  );
}