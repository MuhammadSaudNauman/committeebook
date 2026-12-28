import 'package:committeebook/features/auth/domain/entities/app_user.dart';

import '../../domain/entities/committee.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/committee_repository.dart';
import '../datasources/committee_local_source.dart';
import '../models/committee_model.dart';
import '../models/member_model.dart';

// every operation happens in the local database first (offline-first),
// the sync service uploads it to firestore later
class CommitteeRepositoryImpl implements CommitteeRepository {
  final CommitteeLocalSource local;

  CommitteeRepositoryImpl(this.local);

  @override
  Future<List<Committee>> getCommittees(AppUser user) {
    return local.getCommittees(user.id, user.phone);
  }

  @override
  Future<void> createCommittee(Committee committee) {
    return local.saveCommittee(CommitteeModel.fromEntity(committee));
  }

  @override
  Future<List<Member>> getMembers(String committeeId) {
    return local.getMembers(committeeId);
  }

  @override
  Future<void> addMember(Member member) {
    return local.saveMember(MemberModel.fromEntity(member));
  }

  @override
  Future<void> updateMembers(List<Member> members) async {
    for (final m in members) {
      await local.saveMember(MemberModel.fromEntity(m));
    }
  }
}
