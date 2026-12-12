import 'dart:io';

import 'package:meal_planner/core/storage/cache_store.dart';
import 'package:path_provider/path_provider.dart';

/// Кэш в файле в папке документов (не во временной: она может очиститься).
class FileCacheStore implements CacheStore {
  Future<File> _file(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  @override
  Future<String?> read(String name) async {
    final file = await _file(name);
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> write(String name, String content) async {
    final file = await _file(name);
    await file.writeAsString(content);
  }
}