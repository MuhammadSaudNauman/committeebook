import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:committeebook/core/utils/firestore_helper.dart';

import '../models/payment_model.dart';

// payments from firestore (used only by the sync service)
class PaymentRemoteSource {
  final db = FirebaseFirestore.instance;

  Future<void> save(PaymentModel p) {
    return db.collection('payments').doc(p.id).set(p.toRemoteMap());
  }

  Future<List<PaymentModel>> getPayments(List<String> committeeIds) async {
    final rows = await fetchIn('payments', 'committee_id', committeeIds);
    return rows.map((r) => PaymentModel.fromMap(r)).toList();
  }
}
