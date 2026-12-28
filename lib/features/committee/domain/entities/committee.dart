class Committee {
  final String id;
  final String name;
  final int monthlyAmount;
  final int totalMembers; // number of members = number of months
  final DateTime startDate;
  final String organizerId;

  const Committee({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.totalMembers,
    required this.startDate,
    required this.organizerId,
  });
}
