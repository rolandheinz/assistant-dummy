// People in the company who can use Digital Assistant (User management).
// Prototype data: a mutable list, so changes last while the app runs.
// TODO(backend): GET/POST/PATCH/DELETE /company/users.

enum UserRole {
  admin('Admin', 'Invites people, manages roles and the company Dictionary.'),
  member('Member', 'Uses K for their own meetings.');

  const UserRole(this.label, this.description);
  final String label;
  final String description;
}

class CompanyUser {
  CompanyUser({required this.email, this.name, required this.role, this.invited = false, this.lastActive, this.you = false});

  final String email;

  /// Null until an invited person signs in for the first time.
  final String? name;
  UserRole role;
  bool invited;

  /// "Today", "3 days ago", … Null for invites.
  final String? lastActive;

  /// The signed-in user (can't change their own role or remove themselves).
  final bool you;

  String get displayName => name ?? email;

  String get initials {
    final parts = (name ?? email).split(RegExp(r'[\s@.]+')).where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}

/// Seats in the company's plan.
const companySeats = 10;

final List<CompanyUser> companyUsers = [
  CompanyUser(name: 'Mara Köhler', email: 'mara@company.com', role: UserRole.admin, lastActive: 'Now', you: true),
  CompanyUser(name: 'Tom Berger', email: 'tom@company.com', role: UserRole.member, lastActive: 'Today'),
  CompanyUser(name: 'Priya Nair', email: 'priya@company.com', role: UserRole.admin, lastActive: 'Yesterday'),
  CompanyUser(name: 'Jonas Weber', email: 'jonas@company.com', role: UserRole.member, lastActive: 'Today'),
  CompanyUser(name: 'Lena Fischer', email: 'lena@company.com', role: UserRole.member, lastActive: '3 days ago'),
  CompanyUser(email: 'noah@company.com', role: UserRole.member, invited: true),
];
