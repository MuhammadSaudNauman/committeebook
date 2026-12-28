import 'package:cloud_firestore/cloud_firestore.dart';

// firestore whereIn accepts only 10 values,
// so ids are sent in chunks of 10
Future<List<Map<String, dynamic>>> fetchIn(
    String collection, String field, List<String> ids) async {
  final db = FirebaseFirestore.instance;
  final out = <Map<String, dynamic>>[];

  for (var i = 0; i < ids.length; i += 10) {
    final end = i + 10 > ids.length ? ids.length : i + 10;
    final part = ids.sublist(i, end);
    final snap = await db.collection(collection).where(field, whereIn: part).get();
    for (final d in snap.docs) {
      out.add(d.data());
    }
  }
  return out;
}
