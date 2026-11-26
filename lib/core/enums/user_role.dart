enum UserRole {
  admin,
  manager,
  supervisor;

  String get labelBn {
    switch (this) {
      case UserRole.admin:
        return 'অ্যাডমিন';
      case UserRole.manager:
        return 'ম্যানেজার';
      case UserRole.supervisor:
        return 'সুপারভাইজার';
    }
  }
}
