import 'package:committeebook/core/utils/date_helper.dart';
import 'package:committeebook/features/auth/domain/entities/app_user.dart';
import 'package:committeebook/features/committee/domain/entities/member.dart';
import 'package:committeebook/features/committee/domain/repositories/committee_repository.dart';
import 'package:committeebook/features/payment/domain/entities/payment.dart';
import 'package:committeebook/features/payment/domain/repositories/payment_repository.dart';

import '../entities/profile_stats.dart';

// builds the dashboard numbers from local data (works offline)
class GetProfileStats {
  final CommitteeRepository committeeRepo;
  final PaymentRepository paymentRepo;

  GetProfileStats(this.committeeRepo, this.paymentRepo);

  Future<ProfileStats> call(AppUser user) async {
    final committees = await committeeRepo.getCommittees(user);

    var memberCount = 0;
    var collected = 0;
    var waiting = 0;
    var disputed = 0;
    var myPaid = 0;
    var myDue = 0;
    final history = <HistoryItem>[];

    for (final c in committees) {
      final members = await committeeRepo.getMembers(c.id);
      final payments = await paymentRepo.getPayments(c.id);
      memberCount += members.length;

      for (final p in payments) {
        if (p.status == PaymentStatus.confirmed) collected += p.amount;
        if (p.status == PaymentStatus.paidByMember) waiting++;
        if (p.status == PaymentStatus.disputed) disputed++;
      }

      // find my own member row in this committee (matched by phone)
      Member? me;
      for (final m in members) {
        if (m.phone == user.phone) me = m;
      }
      if (me == null) continue;

      final now = currentMonth(c.startDate, c.totalMembers);
      for (var month = 1; month <= now; month++) {
        var p = Payment.pending(c.id, me.id, month, c.monthlyAmount);
        for (final x in payments) {
          if (x.id == p.id) p = x;
        }

        if (p.status == PaymentStatus.confirmed) {
          myPaid += p.amount;
        } else {
          myDue += p.amount;
        }
        history.add(HistoryItem(
          committeeName: c.name,
          month: month,
          amount: p.amount,
          status: p.status,
        ));
      }
    }

    // latest month first
    history.sort((a, b) => b.month.compareTo(a.month));

    return ProfileStats(
      committees: committees.length,
      members: memberCount,
      collected: collected,
      waiting: waiting,
      disputed: disputed,
      myPaid: myPaid,
      myDue: myDue,
      history: history,
    );
  }
}
