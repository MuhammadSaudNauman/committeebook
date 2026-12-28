import 'package:committeebook/core/utils/date_helper.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/committee.dart';
import '../../domain/entities/member.dart';

// shows who gets the pot this month and how big the pot is
class PotCard extends StatelessWidget {
  final Committee committee;
  final List<Member> members;

  const PotCard({super.key, required this.committee, required this.members});

  @override
  Widget build(BuildContext context) {
    final month = currentMonth(committee.startDate, committee.totalMembers);
    final pot = committee.monthlyAmount * committee.totalMembers;

    // member whose payout turn is this month
    String receiver = 'turn not decided yet';
    for (final m in members) {
      if (m.payoutTurn == month) receiver = m.name;
    }

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This month: $month / ${committee.totalMembers}  '
                '(${monthLabel(committee.startDate, month)})'),
            const SizedBox(height: 4),
            Text('Receiver: $receiver',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Pot: Rs $pot'),
          ],
        ),
      ),
    );
  }
}
