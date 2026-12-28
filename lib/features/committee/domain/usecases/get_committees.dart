import 'package:committeebook/features/auth/domain/entities/app_user.dart';

import '../entities/committee.dart';
import '../repositories/committee_repository.dart';

class GetCommittees {
  final CommitteeRepository repo;

  GetCommittees(this.repo);

  Future<List<Committee>> call(AppUser user) => repo.getCommittees(user);
}
