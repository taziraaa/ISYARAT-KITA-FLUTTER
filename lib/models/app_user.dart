/// Profil pengguna dari dokumen `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;

  /// `user`, `admin`, atau kosong bila dokumen belum punya role.
  final String role;

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  /// Nama depan untuk sapaan; `Pengguna` bila nama kosong.
  String get firstName {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'Pengguna' : trimmed.split(' ').first;
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) => AppUser(
        uid: uid,
        name: data['name']?.toString() ?? '',
        email: data['email']?.toString() ?? '',
        role: data['role']?.toString() ?? '',
      );
}
