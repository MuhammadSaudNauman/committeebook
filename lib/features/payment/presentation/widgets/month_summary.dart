import 'package:flutter/material.dart';

import '../../../committee/domain/entities/committee.dart';
import '../../../committee/domain/entities/member.dart';
import '../../domain/entities/payment.dart';

// collected money of one month, with a progress bar
class MonthSummary extends StatelessWidget {
  final Committee committee;
  final List<Member> members;
  final List<Payment> payments;
  final int month;

  const MonthSummary({
    super.key,
    required this.committee,
    required this.members,
    required this.payments,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final expected = committee.monthlyAmount * members.length;

    var collected = 0;
    var waiting = 0;
    for (final p in payments) {
      if (p.month != month) continue;
      if (p.status == PaymentStatus.confirmed) collected += p.amount;
      if (p.status == PaymentStatus.paidByMember) waiting++;
    }

    final value = expected == 0 ? 0.0 : collected / expected;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Collected: Rs $collected of Rs $expected'),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: value),
            const SizedBox(height: 6),
            Text('$waiting payment(s) waiting for confirmation'),
          ],
        ),
      ),
    );
  }
}
