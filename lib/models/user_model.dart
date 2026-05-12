enum UserRole { student, teacher }

class AppUser {
  final String name;
  final String subtitle;
  final String avatarUrl;
  final UserRole role;

  const AppUser({
    required this.name,
    required this.subtitle,
    required this.avatarUrl,
    required this.role,
  });
}
