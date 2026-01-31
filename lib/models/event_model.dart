class EventModel {
  final String id;
  final String title;
  final String description;
  final String category; // technical, cultural, sports, workshop
  final DateTime startDate;
  final DateTime endDate;
  final String venue;
  final String? imageUrl;
  final List<String> organizers;
  final int maxParticipants;
  final int currentParticipants;
  final double? registrationFee;
  final List<String> registeredUsers;
  final Map<String, dynamic>? additionalInfo;
  final bool isActive;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.venue,
    this.imageUrl,
    required this.organizers,
    this.maxParticipants = 100,
    this.currentParticipants = 0,
    this.registrationFee,
    this.registeredUsers = const [],
    this.additionalInfo,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'venue': venue,
      'imageUrl': imageUrl,
      'organizers': organizers,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      'registrationFee': registrationFee,
      'registeredUsers': registeredUsers,
      'additionalInfo': additionalInfo,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'technical',
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['endDate'] ?? DateTime.now().toIso8601String()),
      venue: json['venue'] ?? '',
      imageUrl: json['imageUrl'],
      organizers: List<String>.from(json['organizers'] ?? []),
      maxParticipants: json['maxParticipants'] ?? 100,
      currentParticipants: json['currentParticipants'] ?? 0,
      registrationFee: json['registrationFee']?.toDouble(),
      registeredUsers: List<String>.from(json['registeredUsers'] ?? []),
      additionalInfo: json['additionalInfo'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    String? venue,
    String? imageUrl,
    List<String>? organizers,
    int? maxParticipants,
    int? currentParticipants,
    double? registrationFee,
    List<String>? registeredUsers,
    Map<String, dynamic>? additionalInfo,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      venue: venue ?? this.venue,
      imageUrl: imageUrl ?? this.imageUrl,
      organizers: organizers ?? this.organizers,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      registrationFee: registrationFee ?? this.registrationFee,
      registeredUsers: registeredUsers ?? this.registeredUsers,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
