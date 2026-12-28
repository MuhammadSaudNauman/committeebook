import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:committeebook/core/errors/failure.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

// firebase auth + firestore (users collection)
class AuthRemoteSource {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  Future<AppUser> register(
      String name, String phone, String email, String password, String role) async {
    final cred = await auth.createUserWithEmailAndPassword(email: email, password: password);

    final user = AppUser(
      id: cred.user!.uid,
      name: name,
      phone: phone,
      email: email,
      role: role,
    );

    await db.collection('users').doc(user.id).set({
      'id': user.id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
    });
    return user;
  }

  Future<AppUser> login(String email, String password) async {
    final cred = await auth.signInWithEmailAndPassword(email: email, password: password);

    final doc = await db.collection('users').doc(cred.user!.uid).get();
    final d = doc.data();
    if (d == null) throw Failure('user profile not found, register again');

    return AppUser(
      id: d['id'],
      name: d['name'],
      phone: d['phone'],
      email: d['email'],
      role: d['role'],
    );
  }

  Future<void> logout() => auth.signOut();

  String? currentUid() => auth.currentUser?.uid;
}
