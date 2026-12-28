import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/committee/domain/entities/committee.dart';
import 'package:committeebook/features/committee/presentation/providers/committee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/payment_provider.dart';
import '../widgets/payment_tile.dart';

class DuesScreen extends ConsumerWidget {
  final Committee committee;

  const DuesScreen({super.key, required this.committee});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    final members = ref.watch(membersProvider(committee.id)).value ?? [];
    final payments = ref.watch(paymentsProvider(committee.id)).value ?? [];

    var dues = ref.read(pendingDuesProvider)(committee, members, payments);

    // member sees only own dues, organizer sees everyone's
    if (!user.isorganizer) {
      final mine = members.where((m) => m.phone == user.phone).map((m) => m.id);
      dues = dues.where((p) => mine.contains(p.memberId)).toList();
    }

    final total = dues.fold<int>(0, (sum, p) => sum + p.amount);

    String nameof(String memberId) {
      for (final m in members) {
        if (m.id == memberId) return m.name;
      }
      return '?';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('pending dues')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Total due: Rs $total  (${dues.length} payments)'),
            ),
          ),
          if (dues.isEmpty) const Center(child: Text('no dues, all clear')),
          for (final p in dues)
            PaymentTile(
              name: '${nameof(p.memberId)} - month ${p.month}',
              payment: p,
              buttons: const [],
            ),
        ],
      ),
    );
  }
}
