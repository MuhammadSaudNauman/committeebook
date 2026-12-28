import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/committee_local_source.dart';
import '../../data/repositories/committee_repository_impl.dart';
import '../../domain/entities/committee.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/committee_repository.dart';
import '../../domain/usecases/add_member.dart';
import '../../domain/usecases/create_committee.dart';
import '../../domain/usecases/generate_payout_order.dart';
import '../../domain/usecases/get_committees.dart';
import '../../domain/usecases/get_members.dart';

final committeeRepoProvider = Provider<CommitteeRepository>((ref) {
  return CommitteeRepositoryImpl(CommitteeLocalSource());
});

final committeesProvider = FutureProvider<List<Committee>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return GetCommittees(ref.read(committeeRepoProvider))(user);
});

final membersProvider =
    FutureProvider.family<List<Member>, String>((ref, committeeId) {
  return GetMembers(ref.read(committeeRepoProvider))(committeeId);
});

final createCommitteeProvider =
    Provider((ref) => CreateCommittee(ref.read(committeeRepoProvider)));
final addMemberProvider =
    Provider((ref) => AddMember(ref.read(committeeRepoProvider)));
final payoutOrderProvider =
    Provider((ref) => GeneratePayoutOrder(ref.read(committeeRepoProvider)));
