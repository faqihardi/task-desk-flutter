class UserModel {
  final String id, fullName, email, department, role;
  final String? avatarUrl;
  final DateTime createdAt;
  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.department,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'],
    fullName: j['full_name'] ?? '',
    email: j['email'] ?? '',
    department: j['department'] ?? '',
    role: j['role'] ?? 'requester',
    avatarUrl: j['avatar_url'],
    createdAt: DateTime.parse(j['created_at']),
  );

  Map<String, dynamic> toUpdateJson() => {
    'full_name': fullName,
    'department': department,
    'avatar_url': avatarUrl,
  };
}
