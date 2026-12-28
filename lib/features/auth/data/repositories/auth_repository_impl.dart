import 'package:committeebook/core/errors/failure.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_source.dart';
import '../datasources/auth_remote_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteSource remote;
  final AuthLocalSource local;

  AuthRepositoryImpl(this.remote, this.local);

  @override
  Future<AppUser> register(
      String name, String phone, String email, String password, String role) async {
    try {
      final user = await remote.register(name, phone, email, password, role);
      await local.saveUser(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw Failure(e.message ?? 'could not register');
    }
  }

  @override
  Future<AppUser> login(String email, String password) async {
    try {
      final user = await remote.login(email, password);
      await local.saveUser(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw Failure(e.message ?? 'could not log in');
    }
  }

  @override
  Future<void> logout() => remote.logout();

  // on app restart: firebase session + local user, no internet needed
  @override
  Future<AppUser?> currentUser() async {
    final uid = remote.currentUid();
    if (uid == null) return null;
    return local.getUser(uid);
  }
}
