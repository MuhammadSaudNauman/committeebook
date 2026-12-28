class Member {
  final String id;
  final String committeeId;
  final String name;
  final String phone;
  final int payoutTurn; // 0 means turn not decided yet

  const Member({
    required this.id,
    required this.committeeId,
    required this.name,
    required this.phone,
    required this.payoutTurn,
  });

  Member withTurn(int turn) {
    return Member(
      id: id,
      committeeId: committeeId,
      name: name,
      phone: phone,
      payoutTurn: turn,
    );
  }
}
