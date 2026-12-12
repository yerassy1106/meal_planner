import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:meal_planner/core/env.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = Env.appVersion;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  /// Версия из самой сборки. Нет плагина (например, в тесте): остаётся Env.
  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = '${info.version}+${info.buildNumber}');
    } on Exception catch (e) {
      log('about: could not read package info ($e)', name: 'about');
    }
  }

  String get _mode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  Widget _row(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.restaurant_menu),
            title: Text('Meal Planner'),
            subtitle: Text('Plan your weekly meals'),
          ),
          _row(Icons.info_outline, 'Version', _version),
          _row(Icons.build_outlined, 'Mode', _mode),
          _row(Icons.layers_outlined, 'Environment', Env.name),
          _row(
            Icons.cloud_outlined,
            'Data source',
            Env.useFakes ? 'Fake data' : 'Live API',
          ),
          _row(Icons.public, 'Catalog host', Env.mealDbHost),
          _row(Icons.storage_outlined, 'Plan host', Env.mockApiHost),
        ],
      ),
    );
  }
}