class User {
  final int id;
  final String name, email, role;
  const User({required this.id, required this.name, required this.email, required this.role});
  bool get isAdmin => role == 'admin';
  factory User.fromJson(Map<String, dynamic> j) => User(id: int.tryParse('${j['id']}') ?? 0, name: '${j['name'] ?? ''}', email: '${j['email'] ?? ''}', role: '${j['role'] ?? ''}');
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'role': role};
}
