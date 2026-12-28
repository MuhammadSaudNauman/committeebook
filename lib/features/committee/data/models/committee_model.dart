import '../../domain/entities/committee.dart';

// entity + map conversion for database/firestore
class CommitteeModel extends Committee {
  final bool isSynced;

  const CommitteeModel({
    required super.id,
    required super.name,
    required super.monthlyAmount,
    required super.totalMembers,
    required super.startDate,
    required super.organizerId,
    this.isSynced = false,
  });

  factory CommitteeModel.fromEntity(Committee c, {bool isSynced = false}) {
    return CommitteeModel(
      id: c.id,
      name: c.name,
      monthlyAmount: c.monthlyAmount,
      totalMembers: c.totalMembers,
      startDate: c.startDate,
      organizerId: c.organizerId,
      isSynced: isSynced,
    );
  }

  // firestore maps have no is_synced, so default is 1 (synced)
  factory CommitteeModel.fromMap(Map<String, dynamic> m) {
    return CommitteeModel(
      id: m['id'],
      name: m['name'],
      monthlyAmount: (m['monthly_amount'] as num).toInt(),
      totalMembers: (m['total_members'] as num).toInt(),
      startDate: DateTime.parse(m['start_date']),
      organizerId: m['organizer_id'],
      isSynced: (m['is_synced'] ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'monthly_amount': monthlyAmount,
      'total_members': totalMembers,
      'start_date': startDate.toIso8601String(),
      'organizer_id': organizerId,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  Map<String, dynamic> toRemoteMap() {
    final m = toMap();
    m.remove('is_synced');
    return m;
  }
}
