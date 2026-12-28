import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:committeebook/core/utils/firestore_helper.dart';

import '../models/committee_model.dart';
import '../models/member_model.dart';

// committees and members from firestore (used only by the sync service)
class CommitteeRemoteSource {
  final db = FirebaseFirestore.instance;

  Future<void> saveCommittee(CommitteeModel c) {
    return db.collection('committees').doc(c.id).set(c.toRemoteMap());
  }

  Future<void> saveMember(MemberModel m) {
    return db.collection('members').doc(m.id).set(m.toRemoteMap());
  }

  // my committees: created by me + where my phone is a member
  Future<List<String>> myCommitteeIds(String userId, String phone) async {
    final ids = <String>{};

    final own = await db
        .collection('committees')
        .where('organizer_id', isEqualTo: userId)
        .get();
    for (final d in own.docs) {
      ids.add(d.id);
    }

    final joined =
        await db.collection('members').where('phone', isEqualTo: phone).get();
    for (final d in joined.docs) {
      ids.add(d.data()['committee_id']);
    }

    return ids.toList();
  }

  Future<List<CommitteeModel>> getCommittees(List<String> ids) async {
    final rows = await fetchIn('committees', 'id', ids);
    return rows.map((r) => CommitteeModel.fromMap(r)).toList();
  }

  Future<List<MemberModel>> getMembers(List<String> ids) async {
    final rows = await fetchIn('members', 'committee_id', ids);
    return rows.map((r) => MemberModel.fromMap(r)).toList();
  }
}
