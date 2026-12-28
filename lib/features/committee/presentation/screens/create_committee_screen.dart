import 'package:committeebook/core/utils/snack.dart';
import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/committee_provider.dart';

class CreateCommitteeScreen extends ConsumerStatefulWidget {
  const CreateCommitteeScreen({super.key});

  @override
  ConsumerState<CreateCommitteeScreen> createState() =>
      _CreateCommitteeScreenState();
}

class _CreateCommitteeScreenState extends ConsumerState<CreateCommitteeScreen> {
  final name = TextEditingController();
  final amount = TextEditingController();
  final total = TextEditingController();
  DateTime start = DateTime.now();

  Future<void> pickdate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => start = d);
  }

  Future<void> save() async {
    final user = ref.read(currentUserProvider)!;
    try {
      await ref.read(createCommitteeProvider)(
        name.text,
        int.tryParse(amount.text) ?? 0,
        int.tryParse(total.text) ?? 0,
        start,
        user.id,
      );
      ref.invalidate(committeesProvider);
      ref.read(syncProvider).run();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) snack(context, e.toString());
    }
  }

  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    total.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('new committee')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'committee name'),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'monthly amount (Rs)'),
            ),
            TextField(
              controller: total,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'total members',
                helperText: 'one month per member',
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('start date'),
              subtitle: Text(start.toString().substring(0, 10)),
              trailing: const Icon(Icons.calendar_today),
              onTap: pickdate,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: save, child: const Text('save')),
          ],
        ),
      ),
    );
  }
}
