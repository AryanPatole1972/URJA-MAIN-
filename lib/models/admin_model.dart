class AdminModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'super_admin', 'admin', 'moderator'
  final List<String> permissions;
  final DateTime createdAt;

  AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.permissions,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'permissions': permissions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    List<String> permissionsList = [];
    
    // Handle permissions safely
    if (json['permissions'] != null) {
      try {
        if (json['permissions'] is List) {
          permissionsList = List<String>.from(json['permissions']);
        } else if (json['permissions'] is String) {
          permissionsList = [json['permissions']];
        }
      } catch (e) {
        print('Error parsing permissions: $e');
        permissionsList = [];
      }
    }
    
    // Handle createdAt safely
    DateTime createdAtDate = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        createdAtDate = DateTime.parse(json['createdAt']);
      }
    } catch (e) {
      print('Error parsing createdAt: $e');
      createdAtDate = DateTime.now();
    }
    
    return AdminModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'moderator',
      permissions: permissionsList,
      createdAt: createdAtDate,
    );
  }

  AdminModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    List<String>? permissions,
    DateTime? createdAt,
  }) {
    return AdminModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission) || role == 'super_admin';
  }
}