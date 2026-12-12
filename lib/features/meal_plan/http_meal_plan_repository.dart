import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';

class HttpMealPlanRepository implements MealPlanRepository {
  HttpMealPlanRepository(this._api);

  final ApiClient _api;

  static const _path = '/meal_plan';

  @override
  Future<List<MealPlanEntry>> getAll() async {
    final json = await _api.getJson(_path);
    if (json is! List) {
      throw const BadResponseException('plan: the answer is not a list');
    }
    return json.map(_parse).toList();
  }

  @override
  Future<MealPlanEntry> getById(String id) async {
    final json = await _api.getJson('$_path/$id');
    return _parse(json);
  }

  @override
  Future<MealPlanEntry> create(MealPlanEntry entry) async {
    final body = entry.toJson()..remove('id');
    final json = await _api.postJson(_path, body);
    return _parse(json);
  }

  @override
  Future<MealPlanEntry> update(MealPlanEntry entry) async {
    final json = await _api.putJson('$_path/${entry.id}', entry.toJson());
    return _parse(json);
  }

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  MealPlanEntry _parse(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('plan: an item is not an object');
    }
    try {
      return MealPlanEntry.fromJson(json);
    } on TypeError catch (e) {
      throw BadResponseException('plan: a field has a wrong type ($e)');
    } on FormatException catch (e) {
      throw BadResponseException('plan: field "day" is not a date ($e)');
    }
  }
}