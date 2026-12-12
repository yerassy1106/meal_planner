import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_navigator.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_form_screen.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_screen.dart';
import 'package:meal_planner/features/profile/about_screen.dart';
import 'package:meal_planner/features/profile/auth_gate.dart';
import 'package:meal_planner/features/profile/profile_screen.dart';
import 'package:meal_planner/features/profile/settings_notifier.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_detail_screen.dart';
import 'package:meal_planner/features/today/today_screen.dart';
import 'package:provider/provider.dart';

class MealPlannerApp extends StatelessWidget {
  const MealPlannerApp({super.key});

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.recipeDetail:
        final recipe = settings.arguments;
        if (recipe is! Recipe) return null;
        return MaterialPageRoute<void>(
          builder: (_) => RecipeDetailScreen(recipe: recipe),
          settings: settings,
        );
      case AppRoutes.mealPlan:
        return MaterialPageRoute<void>(
          builder: (_) => const MealPlanScreen(),
          settings: settings,
        );
      case AppRoutes.mealPlanForm:
        final args = settings.arguments;
        return MaterialPageRoute<MealPlanEntry>(
          builder: (_) => MealPlanFormScreen(
            entry: args is MealPlanEntry ? args : null,
            recipeId: args is Recipe ? args.id : null,
            recipeName: args is Recipe ? args.name : null,
          ),
          settings: settings,
        );
      case AppRoutes.today:
        return MaterialPageRoute<void>(
          builder: (_) => const TodayScreen(),
          settings: settings,
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      case AppRoutes.about:
        return MaterialPageRoute<void>(
          builder: (_) => const AboutScreen(),
          settings: settings,
        );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<SettingsNotifier>().themeMode;
    return MaterialApp(
      title: 'Meal Planner',
      navigatorKey: appNavigatorKey,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: mode,
      home: const AuthGate(),
      onGenerateRoute: _onGenerateRoute,
    );
  }
}