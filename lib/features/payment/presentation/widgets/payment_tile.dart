import 'package:flutter/material.dart';

import '../../domain/entities/payment.dart';

Color statuscolor(String status) {
  switch (status) {
    case PaymentStatus.confirmed:
      return Colors.green;
    case PaymentStatus.paidByMember:
      return Colors.orange;
    case PaymentStatus.disputed:
      return Colors.red;
    default:
      return Colors.grey;
  }
}

class PaymentTile extends StatelessWidget {
  final String name;
  final Payment payment;
  final List<Widget> buttons;

  const PaymentTile({
    super.key,
    required this.name,
    required this.payment,
    required this.buttons,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(name),
      subtitle: Text(
        '${payment.status}  •  Rs ${payment.amount}',
        style: TextStyle(color: statuscolor(payment.status)),
      ),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: buttons),
    );
  }
}
