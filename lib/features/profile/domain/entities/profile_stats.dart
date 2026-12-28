// one line in the "my payments" history
class HistoryItem {
  final String committeeName;
  final int month;
  final int amount;
  final String status;

  const HistoryItem({
    required this.committeeName,
    required this.month,
    required this.amount,
    required this.status,
  });
}

// all numbers shown on the profile dashboard
class ProfileStats {
  final int committees; // committees of this user
  final int members; // members in those committees
  final int collected; // total confirmed money (all members)
  final int waiting; // payments waiting for organizer confirmation
  final int disputed; // disputed payments
  final int myPaid; // my confirmed money
  final int myDue; // my unpaid or unconfirmed money
  final List<HistoryItem> history;

  const ProfileStats({
    required this.committees,
    required this.members,
    required this.collected,
    required this.waiting,
    required this.disputed,
    required this.myPaid,
    required this.myDue,
    required this.history,
  });
}
