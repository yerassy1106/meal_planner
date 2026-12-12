import 'package:flutter/material.dart';
import 'package:meal_planner/core/ui/loading_view.dart';
import 'package:meal_planner/features/profile/auth_notifier.dart';
import 'package:meal_planner/features/profile/login_screen.dart';
import 'package:meal_planner/features/recipes/recipes_screen.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthNotifier>().status;
    return switch (status) {
      AuthStatus.checking => const Scaffold(body: LoadingView()),
      AuthStatus.signedOut => const LoginScreen(),
      AuthStatus.signedIn => const RecipesScreen(),
    };
  }
}