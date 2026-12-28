import 'package:committeebook/core/errors/failure.dart';
import 'package:committeebook/core/utils/id_helper.dart';

import '../entities/committee.dart';
import '../entities/member.dart';
import '../repositories/committee_repository.dart';

class AddMember {
  final CommitteeRepository repo;

  AddMember(this.repo);

  Future<void> call(Committee committee, String name, String phone) async {
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw Failure('enter name and phone');
    }

    final members = await repo.getMembers(committee.id);

    // business rules
    if (members.length >= committee.totalMembers) {
      throw Failure('committee is already full');
    }
    if (members.any((m) => m.phone == phone.trim())) {
      throw Failure('this phone number is already added');
    }

    await repo.addMember(Member(
      id: newId(),
      committeeId: committee.id,
      name: name.trim(),
      phone: phone.trim(),
      payoutTurn: 0,
    ));
  }
}
