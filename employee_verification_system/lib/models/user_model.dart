class UserModel {
  final String username;
  final String email;
  final String role;

  UserModel({required this.username, required this.email, required this.role});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'username': username, 'email': email, 'role': role};
  }
}
