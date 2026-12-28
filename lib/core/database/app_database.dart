import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// local sqlite database used by all three features
class AppDatabase {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'committeebook.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
            'create table users(id text primary key, name text, phone text, email text, role text)');
        await db.execute(
            'create table committees(id text primary key, name text, monthly_amount integer, total_members integer, start_date text, organizer_id text, is_synced integer)');
        await db.execute(
            'create table members(id text primary key, committee_id text, name text, phone text, payout_turn integer, is_synced integer)');
        await db.execute(
            'create table payments(id text primary key, committee_id text, member_id text, month integer, amount integer, status text, updated_at integer, is_synced integer)');
      },
    );
  }
}
