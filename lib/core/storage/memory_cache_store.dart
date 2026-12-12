import 'package:meal_planner/core/storage/cache_store.dart';

/// Кэш в памяти: для web (там нет папки документов) и для тестов.
class MemoryCacheStore implements CacheStore {
  final _data = <String, String>{};

  @override
  Future<String?> read(String name) async => _data[name];

  @override
  Future<void> write(String name, String content) async {
    _data[name] = content;
  }
}