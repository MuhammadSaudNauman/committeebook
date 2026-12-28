import 'package:committeebook/core/errors/failure.dart';

import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class Register {
  final AuthRepository repo;

  Register(this.repo);

  Future<AppUser> call(
      String name, String phone, String email, String password, String role) async {
    if (name.trim().isEmpty || phone.trim().isEmpty || email.trim().isEmpty) {
      throw Failure('fill all fields');
    }
    if (password.length < 6) {
      throw Failure('password must be at least 6 characters');
    }
    return repo.register(name.trim(), phone.trim(), email.trim(), password, role);
  }
}
