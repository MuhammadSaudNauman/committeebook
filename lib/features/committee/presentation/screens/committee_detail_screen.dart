import 'package:committeebook/core/utils/snack.dart';
import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/payment/presentation/screens/dues_screen.dart';
import 'package:committeebook/features/payment/presentation/screens/payments_screen.dart';
import 'package:committeebook/features/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/committee.dart';
import '../providers/committee_provider.dart';
import '../widgets/member_tile.dart';
import '../widgets/pot_card.dart';
import 'payout_schedule_screen.dart';

class CommitteeDetailScreen extends ConsumerWidget {
  final Committee committee;

  const CommitteeDetailScreen({super.key, required this.committee});

  Future<void> addmember(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final phone = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('add member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'name'),
            ),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('add'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(addMemberProvider)(committee, name.text, phone.text);
      ref.invalidate(membersProvider(committee.id));
      ref.read(syncProvider).run();
    } catch (e) {
      if (context.mounted) snack(context, e.toString());
    }
  }

  Future<void> makeorder(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(payoutOrderProvider)(committee.id);
      ref.invalidate(membersProvider(committee.id));
      ref.read(syncProvider).run();
    } catch (e) {
      if (context.mounted) snack(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final members = ref.watch(membersProvider(committee.id)).value ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(committee.name)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monthly: Rs ${committee.monthlyAmount}'),
                  Text('Members: ${members.length} / ${committee.totalMembers}'),
                  Text('Start: ${committee.startDate.toString().substring(0, 10)}'),
                ],
              ),
            ),
          ),
          PotCard(committee: committee, members: members),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.payments),
                  label: const Text('payments'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentsScreen(committee: committee),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.warning_amber),
                  label: const Text('dues'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DuesScreen(committee: committee),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          TextButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: const Text('payout schedule'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PayoutScheduleScreen(committee: committee),
                ),
              );
            },
          ),
          if (user != null && user.isorganizer)
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    icon: const Icon(Icons.person_add),
                    label: const Text('member add'),
                    onPressed: () => addmember(context, ref),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    icon: const Icon(Icons.shuffle),
                    label: const Text('generate payout order'),
                    onPressed: () => makeorder(context, ref),
                  ),
                ),
              ],
            ),
          const Divider(),
          const Text('Members (number = payout turn)'),
          for (final m in members) MemberTile(member: m),
        ],
      ),
    );
  }
}
