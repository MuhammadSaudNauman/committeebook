import 'package:committeebook/core/utils/date_helper.dart';
import 'package:committeebook/core/utils/snack.dart';
import 'package:committeebook/features/auth/domain/entities/app_user.dart';
import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/committee/domain/entities/committee.dart';
import 'package:committeebook/features/committee/domain/entities/member.dart';
import 'package:committeebook/features/committee/presentation/providers/committee_provider.dart';
import 'package:committeebook/features/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/payment.dart';
import '../providers/payment_provider.dart';
import '../widgets/month_summary.dart';
import '../widgets/payment_tile.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  final Committee committee;

  const PaymentsScreen({super.key, required this.committee});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  late int month;

  @override
  void initState() {
    super.initState();
    month = currentMonth(widget.committee.startDate, widget.committee.totalMembers);
  }

  // any action: save locally, refresh the list, then try sync
  Future<void> act(Future<void> Function() job) async {
    try {
      await job();
      ref.invalidate(paymentsProvider(widget.committee.id));
      ref.read(syncProvider).run();
    } catch (e) {
      if (mounted) snack(context, e.toString());
    }
  }

  // payment of this member for this month (pending if not found)
  Payment paymentof(Committee c, Member m, List<Payment> payments) {
    for (final p in payments) {
      if (p.memberId == m.id && p.month == month) return p;
    }
    return Payment.pending(c.id, m.id, month, c.monthlyAmount);
  }

  List<Widget> buttons(Payment p, Member m, AppUser user) {
    final list = <Widget>[];
    final mine = m.phone == user.phone;

    // member can mark own payment as "paid"
    if (mine && p.status == PaymentStatus.pending) {
      list.add(TextButton(
        onPressed: () => act(() => ref.read(markPaidProvider)(p)),
        child: const Text('mark paid'),
      ));
    }

    // organizer can confirm or dispute
    if (user.isorganizer && p.status != PaymentStatus.confirmed) {
      list.add(TextButton(
        onPressed: () => act(() => ref.read(confirmPaymentProvider)(p)),
        child: const Text('confirm', style: TextStyle(color: Colors.green)),
      ));
      if (p.status == PaymentStatus.paidByMember) {
        list.add(TextButton(
          onPressed: () => act(() => ref.read(raiseDisputeProvider)(p)),
          child: const Text('dispute', style: TextStyle(color: Colors.red)),
        ));
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.committee;
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    final members = ref.watch(membersProvider(c.id)).value ?? [];
    final payments = ref.watch(paymentsProvider(c.id)).value ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('payments')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: month > 1 ? () => setState(() => month--) : null,
              ),
              Text('month $month / ${c.totalMembers}'),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed:
                    month < c.totalMembers ? () => setState(() => month++) : null,
              ),
            ],
          ),
          MonthSummary(
            committee: c,
            members: members,
            payments: payments,
            month: month,
          ),
          Expanded(
            child: ListView(
              children: [
                for (final m in members)
                  PaymentTile(
                    name: m.name,
                    payment: paymentof(c, m, payments),
                    buttons: buttons(paymentof(c, m, payments), m, user),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
