class User {
  final int id;
  final String name, email;
  const User({required this.id, required this.name, required this.email});
  Map<String, Object?> toMap() => {'user_id': id, 'name': name, 'email': email};
  factory User.fromMap(Map<String, Object?> map) => User(
    id: map['user_id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
  );
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: (json['id'] as num).toInt(),
    name: json['name'] ?? '',
    email: json['email'] ?? '',
  );
}
