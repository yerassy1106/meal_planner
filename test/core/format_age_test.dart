import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/ui/format_age.dart';

void main() {
  test('formatAge shows just now, minutes, hours and days', () {
    final now = DateTime(2026, 12, 10, 12);
    expect(formatAge(now.subtract(const Duration(seconds: 20)), now), 'just now');
    expect(formatAge(now.subtract(const Duration(minutes: 5)), now), '5 min ago');
    expect(formatAge(now.subtract(const Duration(hours: 2)), now), '2 h ago');
    expect(formatAge(now.subtract(const Duration(days: 3)), now), '3 d ago');
  });
}