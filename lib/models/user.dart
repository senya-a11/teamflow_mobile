class User {
  final int id;
  final String username;
  final String role;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.username,
    required this.role,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      role: json['role'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  bool get isTeamLeader => role == 'team_leader';
  bool get isCrew => role == 'crew';
}
