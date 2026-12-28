import 'package:committeebook/core/utils/date_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/committee.dart';
import '../../domain/entities/member.dart';
import '../providers/committee_provider.dart';

// month by month list: who receives the pot in which month
class PayoutScheduleScreen extends ConsumerWidget {
  final Committee committee;

  const PayoutScheduleScreen({super.key, required this.committee});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider(committee.id)).value ?? [];
    final now = currentMonth(committee.startDate, committee.totalMembers);

    return Scaffold(
      appBar: AppBar(title: const Text('payout schedule')),
      body: ListView(
        children: [
          for (var month = 1; month <= committee.totalMembers; month++)
            ListTile(
              selected: month == now,
              leading: CircleAvatar(child: Text('$month')),
              title: Text(_receiverOf(members, month)),
              subtitle: Text(monthLabel(committee.startDate, month)),
              trailing: month == now
                  ? const Text('this month')
                  : (month < now ? const Icon(Icons.check, color: Colors.green) : null),
            ),
        ],
      ),
    );
  }

  String _receiverOf(List<Member> members, int month) {
    for (final m in members) {
      if (m.payoutTurn == month) return m.name;
    }
    return 'not decided yet';
  }
}
