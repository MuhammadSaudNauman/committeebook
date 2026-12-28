import 'package:committeebook/core/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

import '../models/committee_model.dart';
import '../models/member_model.dart';

// committees and members from sqlite
class CommitteeLocalSource {
  Future<void> saveCommittee(CommitteeModel c) async {
    final db = await AppDatabase.db;
    await db.insert('committees', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // committees I created + committees where my phone is a member
  Future<List<CommitteeModel>> getCommittees(String userId, String phone) async {
    final db = await AppDatabase.db;
    final rows = await db.rawQuery(
      'select * from committees where organizer_id = ? '
      'or id in (select committee_id from members where phone = ?)',
      [userId, phone],
    );
    return rows.map((r) => CommitteeModel.fromMap(r)).toList();
  }

  Future<List<CommitteeModel>> getUnsyncedCommittees() async {
    final db = await AppDatabase.db;
    final rows = await db.query('committees', where: 'is_synced = 0');
    return rows.map((r) => CommitteeModel.fromMap(r)).toList();
  }

  Future<void> saveMember(MemberModel m) async {
    final db = await AppDatabase.db;
    await db.insert('members', m.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MemberModel>> getMembers(String committeeId) async {
    final db = await AppDatabase.db;
    final rows = await db.query(
      'members',
      where: 'committee_id = ?',
      whereArgs: [committeeId],
      orderBy: 'payout_turn, name',
    );
    return rows.map((r) => MemberModel.fromMap(r)).toList();
  }

  Future<List<MemberModel>> getUnsyncedMembers() async {
    final db = await AppDatabase.db;
    final rows = await db.query('members', where: 'is_synced = 0');
    return rows.map((r) => MemberModel.fromMap(r)).toList();
  }
}
