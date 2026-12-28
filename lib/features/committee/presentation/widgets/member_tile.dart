import 'package:flutter/material.dart';

import '../../domain/entities/member.dart';

class MemberTile extends StatelessWidget {
  final Member member;

  const MemberTile({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final turn = member.payoutTurn == 0 ? '-' : '${member.payoutTurn}';

    return ListTile(
      leading: CircleAvatar(child: Text(turn)),
      title: Text(member.name),
      subtitle: Text(member.phone),
    );
  }
}
