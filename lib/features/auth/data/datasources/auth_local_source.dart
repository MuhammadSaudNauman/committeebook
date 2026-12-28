import 'package:committeebook/core/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/app_user.dart';

// saves the user on the phone so the app opens offline
class AuthLocalSource {
  Future<void> saveUser(AppUser u) async {
    final db = await AppDatabase.db;
    await db.insert(
      'users',
      {
        'id': u.id,
        'name': u.name,
        'phone': u.phone,
        'email': u.email,
        'role': u.role,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppUser?> getUser(String id) async {
    final db = await AppDatabase.db;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;

    final r = rows.first;
    return AppUser(
      id: r['id'] as String,
      name: r['name'] as String,
      phone: r['phone'] as String,
      email: r['email'] as String,
      role: r['role'] as String,
    );
  }
}
