import '../payment/data/models/payment_model.dart';
import '../payment/domain/entities/payment.dart';

// decides which version wins when two phones changed the same payment
class ConflictResolver {
  PaymentModel resolve(PaymentModel local, PaymentModel remote) {
    // 1) same status: nothing to resolve
    if (local.status == remote.status) return local;

    final both = {local.status, remote.status};

    // 2) one side is still pending: the newer one wins
    if (both.contains(PaymentStatus.pending)) {
      return local.updatedAt >= remote.updatedAt ? local : remote;
    }

    // 3) member said "paid" and organizer said "confirmed": confirmed wins
    if (both.contains(PaymentStatus.paidByMember) &&
        both.contains(PaymentStatus.confirmed)) {
      return local.status == PaymentStatus.confirmed ? local : remote;
    }

    // 4) anything else (e.g. confirmed vs disputed): mark as disputed
    return local.copyWith(
      status: PaymentStatus.disputed,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
