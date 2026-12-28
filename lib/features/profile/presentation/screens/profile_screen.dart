import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/payment/domain/entities/payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Widget statbox(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  String statusText(String s) {
    if (s == PaymentStatus.confirmed) return 'confirmed';
    if (s == PaymentStatus.paidByMember) return 'waiting confirmation';
    if (s == PaymentStatus.disputed) return 'disputed';
    return 'pending';
  }

  Color statusColor(String s) {
    if (s == PaymentStatus.confirmed) return Colors.green;
    if (s == PaymentStatus.paidByMember) return Colors.orange;
    if (s == PaymentStatus.disputed) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    final stats = ref.watch(profileStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('my profile')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // profile card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    child: Text(
                      user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(user.phone),
                        Text(user.email),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(user.isorganizer ? 'organizer' : 'member'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          stats.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('error: $e')),
            data: (s) {
              final boxes = user.isorganizer
                  ? [
                      statbox('committees', '${s.committees}', Icons.groups,
                          Colors.blue),
                      statbox('total members', '${s.members}', Icons.person,
                          Colors.indigo),
                      statbox('collected', 'Rs ${s.collected}', Icons.savings,
                          Colors.green),
                      statbox('waiting for confirm', '${s.waiting}',
                          Icons.hourglass_bottom, Colors.orange),
                    ]
                  : [
                      statbox('committees', '${s.committees}', Icons.groups,
                          Colors.blue),
                      statbox('i paid (confirmed)', 'Rs ${s.myPaid}',
                          Icons.check_circle, Colors.green),
                      statbox('i still owe', 'Rs ${s.myDue}',
                          Icons.warning_amber, Colors.red),
                      statbox('disputed', '${s.disputed}', Icons.report,
                          Colors.orange),
                    ];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.7,
                    children: boxes,
                  ),
                  const SizedBox(height: 8),
                  const Text('my payments',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (s.history.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('no payments yet'),
                    ),
                  for (final h in s.history)
                    ListTile(
                      dense: true,
                      title: Text('${h.committeeName}  (month ${h.month})'),
                      subtitle: Text(statusText(h.status),
                          style: TextStyle(color: statusColor(h.status))),
                      trailing: Text('Rs ${h.amount}'),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('logout'),
            onPressed: () async {
              // take what we need before the screen is closed
              final logout = ref.read(logoutProvider);
              final notifier = ref.read(currentUserProvider.notifier);
              Navigator.pop(context);
              await logout();
              notifier.state = null;
            },
          ),
        ],
      ),
    );
  }
}
