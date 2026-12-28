import 'package:committeebook/core/errors/failure.dart';

import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class Login {
  final AuthRepository repo;

  Login(this.repo);

  Future<AppUser> call(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw Failure('enter email and password');
    }
    return repo.login(email.trim(), password);
  }
}
