import '../../domain/entities/member.dart';

class MemberModel extends Member {
  final bool isSynced;

  const MemberModel({
    required super.id,
    required super.committeeId,
    required super.name,
    required super.phone,
    required super.payoutTurn,
    this.isSynced = false,
  });

  factory MemberModel.fromEntity(Member m, {bool isSynced = false}) {
    return MemberModel(
      id: m.id,
      committeeId: m.committeeId,
      name: m.name,
      phone: m.phone,
      payoutTurn: m.payoutTurn,
      isSynced: isSynced,
    );
  }

  factory MemberModel.fromMap(Map<String, dynamic> m) {
    return MemberModel(
      id: m['id'],
      committeeId: m['committee_id'],
      name: m['name'],
      phone: m['phone'],
      payoutTurn: (m['payout_turn'] as num).toInt(),
      isSynced: (m['is_synced'] ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'committee_id': committeeId,
      'name': name,
      'phone': phone,
      'payout_turn': payoutTurn,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  Map<String, dynamic> toRemoteMap() {
    final m = toMap();
    m.remove('is_synced');
    return m;
  }
}
