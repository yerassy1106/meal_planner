import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/core/ui/empty_view.dart';
import 'package:meal_planner/core/ui/error_messages.dart';
import 'package:meal_planner/core/ui/error_view.dart';
import 'package:meal_planner/core/ui/format_date.dart';
import 'package:meal_planner/core/ui/loading_view.dart';
import 'package:meal_planner/features/today/today_item.dart';
import 'package:meal_planner/features/today/today_notifier.dart';
import 'package:provider/provider.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<TodayNotifier>().load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TodayNotifier>();
    return Scaffold(
      appBar: AppBar(title: Text('Today, ${formatDate(DateTime.now())}')),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(TodayNotifier state) {
    if (state.loading) return const LoadingView();
    final error = state.error;
    if (error != null) {
      return ErrorView(message: messageFor(error), onRetry: state.load);
    }
    if (state.items.isEmpty) {
      return const EmptyView(message: 'Nothing planned for today');
    }
    return ListView.builder(
      itemCount: state.items.length,
      itemBuilder: (context, index) => _buildItem(state.items[index]),
    );
  }

  Widget _buildItem(TodayItem item) {
    final recipe = item.recipe;
    final details = item.details;
    final entry = item.entry;
    final base = '${entry.mealType} • ${entry.servings} serv.';
    return ListTile(
      leading: Icon(
        entry.done ? Icons.check_circle : Icons.radio_button_unchecked,
      ),
      title: Text(item.title),
      subtitle: Text(details == null ? base : '$base\n$details'),
      isThreeLine: details != null,
      onTap: recipe == null
          ? null
          : () => Navigator.pushNamed(
                context,
                AppRoutes.recipeDetail,
                arguments: recipe,
              ),
    );
  }
}