import 'package:flutter/material.dart';
import 'package:meal_planner/core/app_routes.dart';
import 'package:meal_planner/features/profile/auth_notifier.dart';
import 'package:meal_planner/features/profile/profile_avatar.dart';
import 'package:meal_planner/features/profile/settings_notifier.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthNotifier>().logout();
    navigator.popUntil((route) => route.isFirst);
  }

  Widget _buildThemePicker(BuildContext context, ThemeMode current) {
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(value: ThemeMode.system, label: Text('System')),
        ButtonSegment(value: ThemeMode.light, label: Text('Light')),
        ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
      ],
      selected: {current},
      onSelectionChanged: (selection) =>
          context.read<SettingsNotifier>().setThemeMode(selection.first),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthNotifier>().email;
    final mode = context.watch<SettingsNotifier>().themeMode;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ProfileAvatar(),
          const SizedBox(height: 8),
          Text(
            email ?? 'Signed in',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          const Text('Theme'),
          const SizedBox(height: 8),
          _buildThemePicker(context, mode),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.about),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}