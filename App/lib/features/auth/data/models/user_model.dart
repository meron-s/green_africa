class User {
  final String id;
  final String firstname;
  final String lastname;
  final String email;
  final String mobile;
  final String role;
  final String token;

  const User({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.mobile,
    required this.role,
    required this.token,
  });

  String get fullName => '$firstname $lastname';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      firstname: json['firstname']?.toString() ?? '',
      lastname: json['lastname']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      role: (json['role']?.toString() ?? 'user').toLowerCase(),
      token: json['token']?.toString() ?? '',
    );
  }
}
