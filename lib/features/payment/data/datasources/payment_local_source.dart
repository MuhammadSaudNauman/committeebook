import 'package:committeebook/core/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

import '../models/payment_model.dart';

// payments from sqlite
class PaymentLocalSource {
  Future<void> save(PaymentModel p) async {
    final db = await AppDatabase.db;
    await db.insert('payments', p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<PaymentModel?> getPayment(String id) async {
    final db = await AppDatabase.db;
    final rows = await db.query('payments', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return PaymentModel.fromMap(rows.first);
  }

  Future<List<PaymentModel>> getPayments(String committeeId) async {
    final db = await AppDatabase.db;
    final rows = await db.query(
      'payments',
      where: 'committee_id = ?',
      whereArgs: [committeeId],
    );
    return rows.map((r) => PaymentModel.fromMap(r)).toList();
  }

  Future<List<PaymentModel>> getUnsynced() async {
    final db = await AppDatabase.db;
    final rows = await db.query('payments', where: 'is_synced = 0');
    return rows.map((r) => PaymentModel.fromMap(r)).toList();
  }
}
