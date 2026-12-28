import 'package:flutter/material.dart';

import '../../domain/entities/committee.dart';

class CommitteeCard extends StatelessWidget {
  final Committee committee;
  final VoidCallback onTap;

  const CommitteeCard({super.key, required this.committee, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.groups)),
        title: Text(committee.name),
        subtitle: Text(
            'Rs ${committee.monthlyAmount} / month  •  ${committee.totalMembers} members'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
