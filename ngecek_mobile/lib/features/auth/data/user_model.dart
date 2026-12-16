/// Peran pengguna sesuai backend (`users.role`).
enum UserRole {
  mahasiswa('mahasiswa', 'Mahasiswa'),
  admin('admin', 'Admin');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  static UserRole fromString(String? raw) {
    return raw?.toLowerCase() == 'admin' ? UserRole.admin : UserRole.mahasiswa;
  }
}

/// Model pengguna yang sedang login.
class AppUser {
  const AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.nim,
  });

  final int id;
  final String nama;
  final String email;
  final String? nim;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isMahasiswa => role == UserRole.mahasiswa;

  /// Huruf pertama nama untuk avatar.
  String get initial {
    final trimmed = nama.trim();
    return trimmed.isEmpty ? 'U' : trimmed[0].toUpperCase();
  }

  /// Nama panggilan singkat untuk sapaan di Beranda ("Halo, Luthfi!").
  String get firstName {
    final parts = nama.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? nama : parts.first;
  }

  AppUser copyWith({
    int? id,
    String? nama,
    String? email,
    String? nim,
    UserRole? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      nim: nim ?? this.nim,
      role: role ?? this.role,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num).toInt(),
      nama: (json['nama'] ?? json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      nim: json['nim'] as String?,
      role: UserRole.fromString(json['role'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'email': email,
    'nim': nim,
    'role': role.value,
  };
}
