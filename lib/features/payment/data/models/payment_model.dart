import '../../domain/entities/payment.dart';

class PaymentModel extends Payment {
  final bool isSynced;

  const PaymentModel({
    required super.id,
    required super.committeeId,
    required super.memberId,
    required super.month,
    required super.amount,
    required super.status,
    required super.updatedAt,
    this.isSynced = false,
  });

  factory PaymentModel.fromEntity(Payment p, {bool isSynced = false}) {
    return PaymentModel(
      id: p.id,
      committeeId: p.committeeId,
      memberId: p.memberId,
      month: p.month,
      amount: p.amount,
      status: p.status,
      updatedAt: p.updatedAt,
      isSynced: isSynced,
    );
  }

  factory PaymentModel.fromMap(Map<String, dynamic> m) {
    return PaymentModel(
      id: m['id'],
      committeeId: m['committee_id'],
      memberId: m['member_id'],
      month: (m['month'] as num).toInt(),
      amount: (m['amount'] as num).toInt(),
      status: m['status'],
      updatedAt: (m['updated_at'] as num).toInt(),
      isSynced: (m['is_synced'] ?? 1) == 1,
    );
  }

  PaymentModel copyWith({String? status, int? updatedAt, bool? isSynced}) {
    return PaymentModel(
      id: id,
      committeeId: committeeId,
      memberId: memberId,
      month: month,
      amount: amount,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'committee_id': committeeId,
      'member_id': memberId,
      'month': month,
      'amount': amount,
      'status': status,
      'updated_at': updatedAt,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  Map<String, dynamic> toRemoteMap() {
    final m = toMap();
    m.remove('is_synced');
    return m;
  }
}
