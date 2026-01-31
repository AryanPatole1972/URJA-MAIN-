class SportModel {
  final String id;
  final String name;
  final String description;
  final String category;

  SportModel({
    required this.id,
    required this.name,
    required this.description,
    this.category = 'general',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
    };
  }

  factory SportModel.fromJson(Map<String, dynamic> json) {
    return SportModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general', // Default to 'general' if missing
    );
  }

  SportModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
  }) {
    return SportModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
    );
  }
}