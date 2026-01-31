class TeamModel {
  final String id;
  final String name;
  final String sport;
  final String? sportId;
  final String? captain;
  final String? description;
  final List<Player> players;

  TeamModel({
    required this.id,
    required this.name,
    required this.sport,
    this.sportId,
    this.captain,
    this.description,
    required this.players,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sport': sportId ?? sport,
      'captain': captain,
      'description': description,
      'players': players.map((player) => player.toJson()).toList(),
    };
  }

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    List<Player> playersList = [];
    if (json['players'] != null) {
      playersList = (json['players'] as List)
        .map((player) => Player.fromJson(player))
        .toList();
    }
    
    // Handle sport field - can be string, ObjectId, or populated object
    String sportValue = '';
    String? sportIdValue;
    if (json['sport'] != null) {
      if (json['sport'] is String) {
        sportValue = json['sport'];
        sportIdValue = json['sport']; // If it's a string, assume it's the ID
      } else if (json['sport'] is Map<String, dynamic>) {
        // Handle populated sport object
        sportValue = json['sport']['name'] ?? '';
        sportIdValue = json['sport']['_id'] ?? json['sport']['id'];
      } else {
        // Handle ObjectId (when sport is not populated in nested team objects)
        sportIdValue = json['sport'].toString();
        sportValue = sportIdValue ?? ''; // Use ID as name fallback
      }
    }
    
    return TeamModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      sport: sportValue,
      sportId: sportIdValue,
      captain: json['captain'],
      description: json['description'],
      players: playersList,
    );
  }

  TeamModel copyWith({
    String? id,
    String? name,
    String? sport,
    String? sportId,
    String? captain,
    String? description,
    List<Player>? players,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sport: sport ?? this.sport,
      sportId: sportId ?? this.sportId,
      captain: captain ?? this.captain,
      description: description ?? this.description,
      players: players ?? this.players,
    );
  }
}

class Player {
  final String name;
  final String? position;

  Player({
    required this.name,
    this.position,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'position': position,
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      name: json['name'] ?? '',
      position: json['position'],
    );
  }
}