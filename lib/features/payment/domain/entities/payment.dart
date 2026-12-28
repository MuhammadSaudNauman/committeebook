// the 4 payment statuses
class PaymentStatus {
  static const pending = 'pending';
  static const paidByMember = 'paid_by_member';
  static const confirmed = 'confirmed';
  static const disputed = 'disputed';
}

class Payment {
  final String id;
  final String committeeId;
  final String memberId;
  final int month;
  final int amount;
  final String status;
  final int updatedAt; // milliseconds

  const Payment({
    required this.id,
    required this.committeeId,
    required this.memberId,
    required this.month,
    required this.amount,
    required this.status,
    required this.updatedAt,
  });

  // fixed id so two phones never create two rows for the same payment
  static String makeId(String committeeId, String memberId, int month) {
    return '${committeeId}_${memberId}_$month';
  }

  // until some action happens, a payment is treated as "pending"
  factory Payment.pending(
      String committeeId, String memberId, int month, int amount) {
    return Payment(
      id: makeId(committeeId, memberId, month),
      committeeId: committeeId,
      memberId: memberId,
      month: month,
      amount: amount,
      status: PaymentStatus.pending,
      updatedAt: 0,
    );
  }

  Payment withStatus(String newStatus) {
    return Payment(
      id: id,
      committeeId: committeeId,
      memberId: memberId,
      month: month,
      amount: amount,
      status: newStatus,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
