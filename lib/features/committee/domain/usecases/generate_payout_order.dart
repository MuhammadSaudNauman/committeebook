import 'package:committeebook/core/errors/failure.dart';

import '../entities/member.dart';
import '../repositories/committee_repository.dart';

// gives members a random payout turn (1, 2, 3...)
class GeneratePayoutOrder {
  final CommitteeRepository repo;

  GeneratePayoutOrder(this.repo);

  Future<void> call(String committeeId) async {
    final members = await repo.getMembers(committeeId);
    if (members.length < 2) throw Failure('add at least 2 members first');

    final list = List<Member>.of(members);
    list.shuffle();

    final updated = <Member>[];
    for (var i = 0; i < list.length; i++) {
      updated.add(list[i].withTurn(i + 1));
    }
    await repo.updateMembers(updated);
  }
}
