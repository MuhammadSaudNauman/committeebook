import 'package:committeebook/core/errors/failure.dart';
import 'package:committeebook/core/utils/id_helper.dart';

import '../entities/committee.dart';
import '../repositories/committee_repository.dart';

class CreateCommittee {
  final CommitteeRepository repo;

  CreateCommittee(this.repo);

  Future<void> call(String name, int amount, int total, DateTime start,
      String organizerId) async {
    if (name.trim().isEmpty) throw Failure('enter committee name');
    if (amount <= 0) throw Failure('enter a valid monthly amount');
    if (total < 2) throw Failure('at least 2 members are needed');

    await repo.createCommittee(Committee(
      id: newId(),
      name: name.trim(),
      monthlyAmount: amount,
      totalMembers: total,
      startDate: start,
      organizerId: organizerId,
    ));
  }
}
