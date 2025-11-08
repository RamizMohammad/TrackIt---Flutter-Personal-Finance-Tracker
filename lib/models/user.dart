class AppUser {
  final String email;
  final String passwordHash; // SHA-256
  AppUser({required this.email, required this.passwordHash});

  Map<String, dynamic> toMap() => {'email': email, 'passwordHash': passwordHash};
  factory AppUser.fromMap(Map<String, dynamic> map) =>
      AppUser(email: map['email'], passwordHash: map['passwordHash']);
}
