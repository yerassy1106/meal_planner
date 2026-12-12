import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:provider/provider.dart';

class PlanBadgeButton extends StatelessWidget {
  const PlanBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    // select: кнопка перестраивается только при смене числа невыполненных
    // записей, а не при каждом notifyListeners (загрузка, ошибка).
    final open = context.select<MealPlanNotifier, int>(
      (n) => n.items.where((e) => !e.done).length,
    );
    return IconButton(
      tooltip: 'My plan',
      icon: Badge(
        isLabelVisible: open > 0,
        label: Text('$open'),
        child: const Icon(Icons.calendar_month),
      ),
      onPressed: () => Navigator.pushNamed(context, AppRoutes.mealPlan),
    );
  }
}