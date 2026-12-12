import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/core/ui/breakpoints.dart';
import 'package:meal_planner/core/ui/empty_view.dart';
import 'package:meal_planner/core/ui/error_messages.dart';
import 'package:meal_planner/core/ui/error_view.dart';
import 'package:meal_planner/core/ui/loading_view.dart';
import 'package:meal_planner/core/ui/stale_banner.dart';
import 'package:meal_planner/features/meal_plan/plan_badge_button.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipes_notifier.dart';
import 'package:provider/provider.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<RecipesNotifier>().load());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      unawaited(context.read<RecipesNotifier>().load(query.trim()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RecipesNotifier>();
    final staleSince = state.staleSince;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          IconButton(
            tooltip: 'Today',
            icon: const Icon(Icons.today),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.today),
          ),
          const PlanBadgeButton(),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              decoration: const InputDecoration(
                hintText: 'Search recipes',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          if (staleSince != null)
            StaleBanner(
              savedAt: staleSince,
              onRetry: () => state.load(_controller.text.trim()),
            ),
          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  Widget _buildBody(RecipesNotifier state) {
    if (state.loading) return const LoadingView();
    final error = state.error;
    if (error != null) {
      return ErrorView(
        message: messageFor(error),
        onRetry: () => state.load(_controller.text.trim()),
      );
    }
    if (state.items.isEmpty) {
      return const EmptyView(message: 'No recipes found');
    }
    return RefreshIndicator(
      onRefresh: () => state.refresh(_controller.text.trim()),
      // LayoutBuilder знает ширину, которую дал родитель: от 600 px сетка.
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >= Breakpoints.wide
                ? _buildGrid(state.items)
                : _buildList(state.items),
      ),
    );
  }

  Widget _buildList(List<Recipe> items) {
    return ListView.builder(
      // Даже короткий список можно потянуть вниз для обновления.
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildTile(items[index]),
    );
  }

  /// Сетка для широкого экрана. Высота карточки умножается на масштаб
  /// шрифта, поэтому крупный шрифт не обрезается (нет overflow).
  Widget _buildGrid(List<Recipe> items) {
    final height = MediaQuery.textScalerOf(context).scale(96);
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: height,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => Card(
        child: Center(child: _buildTile(items[index])),
      ),
    );
  }

  Widget _buildTile(Recipe recipe) {
    return ListTile(
      leading: const Icon(Icons.restaurant),
      title: Text(recipe.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${recipe.category} • ${recipe.area}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text('${recipe.ingredientCount} ingr.'),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.recipeDetail,
        arguments: recipe,
      ),
    );
  }
}
