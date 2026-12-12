import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/core/ui/breakpoints.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:url_launcher/url_launcher.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  Future<void> _openYoutube(BuildContext context, String link) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(link);
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  Widget _buildImage() {
    if (recipe.thumbnail.isEmpty) {
      return const Icon(Icons.restaurant, size: 96);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        recipe.thumbnail,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.broken_image, size: 96),
      ),
    );
  }

  /// Текстовая часть: одинаковая для узкого и широкого экрана.
  List<Widget> _buildInfo(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final youtube = recipe.youtube;
    return [
      Text(recipe.name, style: textTheme.headlineSmall),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          Chip(label: Text(recipe.category)),
          Chip(label: Text(recipe.area)),
        ],
      ),
      const SizedBox(height: 16),
      Text('Ingredients', style: textTheme.titleMedium),
      for (final item in recipe.ingredients)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.check_circle_outline),
          title: Text(item.name),
          trailing: Text(item.measure),
        ),
      const SizedBox(height: 16),
      Text('Instructions', style: textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(recipe.instructions),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.mealPlanForm,
          arguments: recipe,
        ),
        icon: const Icon(Icons.calendar_month),
        label: const Text('Add to my plan'),
      ),
      if (youtube != null) ...[
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _openYoutube(context, youtube),
          icon: const Icon(Icons.play_circle_outline),
          label: const Text('Watch on YouTube'),
        ),
      ],
    ];
  }

  Widget _buildNarrow(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: _buildImage()),
        const SizedBox(height: 16),
        ..._buildInfo(context),
      ],
    );
  }

  /// Широкий экран: фото слева, текст справа (прокручивается отдельно).
  Widget _buildWide(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 320,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildImage(),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: _buildInfo(context),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(recipe.name)),
      body: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >= Breakpoints.wide
                ? _buildWide(context)
                : _buildNarrow(context),
      ),
    );
  }
}