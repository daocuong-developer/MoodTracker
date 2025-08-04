class User {
  final String userId;
  final String email;
  final String passwordHash;
  final String displayName;

  User({
    required this.userId,
    required this.email,
    required this.passwordHash,
    required this.displayName,
  });

  Map<String, dynamic> toMap() => {
    'UserId': userId,
    'Email': email,
    'PasswordHash': passwordHash,
    'DisplayName': displayName,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    userId: map['UserId'],
    email: map['Email'],
    passwordHash: map['PasswordHash'],
    displayName: map['DisplayName'],
  );
}
