class UserModel {
  final int? id;
  final String nama;
  final String email;
  final String password;
  final String role; // 'admin' | 'user'

  UserModel({
    this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nama': nama,
      'email': email,
      'password': password,
      'role': role,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      nama: map['nama'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      role: map['role'] as String? ?? 'user',
    );
  }

  UserModel copyWith({
    int? id,
    String? nama,
    String? email,
    String? password,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
    );
  }
}
