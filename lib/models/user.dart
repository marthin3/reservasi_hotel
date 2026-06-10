class User {
  final int? id;
  final String username;
  final String password;
  final String role;

  User({
    this.id,
    required this.username,
    required this.password,
    this.role = 'resepsionis',
  });

  // Mengubah object User menjadi Map (untuk disimpan ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
    };
  }

  // Mengubah Map dari SQLite menjadi object User
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      role: map['role'],
    );
  }
}