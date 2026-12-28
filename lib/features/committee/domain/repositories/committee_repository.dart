import 'package:committeebook/features/auth/domain/entities/app_user.dart';

import '../entities/committee.dart';
import '../entities/member.dart';

abstract class CommitteeRepository {
  Future<List<Committee>> getCommittees(AppUser user);

  Future<void> createCommittee(Committee committee);

  Future<List<Member>> getMembers(String committeeId);

  Future<void> addMember(Member member);

  Future<void> updateMembers(List<Member> members);
}
