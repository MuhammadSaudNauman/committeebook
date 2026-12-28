import 'package:committeebook/core/utils/date_helper.dart';
import 'package:committeebook/features/committee/domain/entities/committee.dart';
import 'package:committeebook/features/committee/domain/entities/member.dart';

import '../entities/payment.dart';

// payments from month 1 until now that are not confirmed
class GetPendingDues {
  List<Payment> call(
      Committee committee, List<Member> members, List<Payment> payments) {
    final now = currentMonth(committee.startDate, committee.totalMembers);
    final dues = <Payment>[];

    for (final m in members) {
      for (var month = 1; month <= now; month++) {
        final id = Payment.makeId(committee.id, m.id, month);
        final found = payments.where((p) => p.id == id);

        final p = found.isEmpty
            ? Payment.pending(committee.id, m.id, month, committee.monthlyAmount)
            : found.first;

        if (p.status != PaymentStatus.confirmed) dues.add(p);
      }
    }
    return dues;
  }
}
