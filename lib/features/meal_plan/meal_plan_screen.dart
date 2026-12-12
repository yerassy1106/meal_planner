import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/core/ui/empty_view.dart';
import 'package:meal_planner/core/ui/error_messages.dart';
import 'package:meal_planner/core/ui/error_view.dart';
import 'package:meal_planner/core/ui/format_date.dart';
import 'package:meal_planner/core/ui/loading_view.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:provider/provider.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  final _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<MealPlanNotifier>().load());
    });
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _showError(ApiException? error) {
    if (error == null) return;
    // 404: notifier уже убрал запись из списка, просто объясняем почему.
    _showMessage(
      error is NotFoundException
          ? 'This entry is gone. The list is updated.'
          : messageFor(error),
    );
  }

  Future<void> _toggle(MealPlanEntry entry) async {
    if (_busyIds.contains(entry.id)) return;
    setState(() => _busyIds.add(entry.id));
    final error = await context.read<MealPlanNotifier>().toggleDone(entry);
    if (!mounted) return;
    setState(() => _busyIds.remove(entry.id));
    _showError(error);
  }

  Future<bool> _confirmRemove(MealPlanEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text('Remove "${entry.recipeName}" from your plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;
    final error = await context.read<MealPlanNotifier>().remove(entry);
    _showError(error);
    // Всегда false: запись уходит из списка только по ответу сервера.
    return false;
  }

  Future<void> _openForm([MealPlanEntry? entry]) async {
    final saved = await Navigator.pushNamed<MealPlanEntry>(
      context,
      AppRoutes.mealPlanForm,
      arguments: entry,
    );
    if (saved == null || !mounted) return;
    _showMessage('${saved.recipeName} saved');
  }

  String _subtitleFor(MealPlanEntry entry) {
    final base =
        '${formatDate(entry.day)} • ${entry.mealType} • ${entry.servings} serv.';
    final note = entry.note;
    return note == null ? base : '$base\n$note';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MealPlanNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('My plan')),
      body: _buildBody(state),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add to plan',
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(MealPlanNotifier state) {
    if (state.loading) return const LoadingView();
    final error = state.error;
    if (error != null) {
      return ErrorView(message: messageFor(error), onRetry: state.load);
    }
    if (state.items.isEmpty) {
      return const EmptyView(message: 'Your plan is empty');
    }
    return RefreshIndicator(
      onRefresh: state.refresh,
      child: ListView.builder(
        // Даже короткий список можно потянуть вниз для обновления.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.items.length,
        itemBuilder: (context, index) => _buildItem(state.items[index]),
      ),
    );
  }

  Widget _buildItem(MealPlanEntry entry) {
    final busy = _busyIds.contains(entry.id);
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmRemove(entry),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        leading: IconButton(
          tooltip: entry.done ? 'Mark as not done' : 'Mark as done',
          icon: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  entry.done
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
          onPressed: busy ? null : () => _toggle(entry),
        ),
        title: Text(entry.recipeName),
        subtitle: Text(_subtitleFor(entry)),
        isThreeLine: entry.note != null,
        onTap: () => _openForm(entry),
      ),
    );
  }
}