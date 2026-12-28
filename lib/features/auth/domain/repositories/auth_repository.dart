import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> register(
      String name, String phone, String email, String password, String role);

  Future<AppUser> login(String email, String password);

  Future<void> logout();

  Future<AppUser?> currentUser();
}
