class AppUser {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String role; // 'organizer' or 'member'

  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
  });

  bool get isorganizer => role == 'organizer';
}
