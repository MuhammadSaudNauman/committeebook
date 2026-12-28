import '../entities/member.dart';
import '../repositories/committee_repository.dart';

class GetMembers {
  final CommitteeRepository repo;

  GetMembers(this.repo);

  Future<List<Member>> call(String committeeId) => repo.getMembers(committeeId);
}
