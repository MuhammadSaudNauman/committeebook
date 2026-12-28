import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_local_source.dart';
import '../../data/datasources/auth_remote_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register.dart';

final authRepoProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(AuthRemoteSource(), AuthLocalSource());
});

// current logged-in user (null means not logged in)
final currentUserProvider = StateProvider<AppUser?>((ref) => null);

final loginProvider = Provider((ref) => Login(ref.read(authRepoProvider)));
final registerProvider = Provider((ref) => Register(ref.read(authRepoProvider)));
final logoutProvider = Provider((ref) => Logout(ref.read(authRepoProvider)));
