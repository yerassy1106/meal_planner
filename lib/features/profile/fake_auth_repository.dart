import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/profile/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<String> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (password != 'password123') throw const UnauthorizedException();
    return 'fake-token-${email.hashCode}';
  }
}