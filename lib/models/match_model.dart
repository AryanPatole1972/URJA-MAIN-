import 'team_model.dart';

class MatchModel {
  final String id;
  final String sport;
  final TeamModel team1;
  final TeamModel team2;
  final DateTime startTime;
  final String? venue;
  final String? description;
  final String status;
  final int? team1Score;
  final int? team2Score;
  final List<HistoryEvent> history;

  MatchModel({
    required this.id,
    required this.sport,
    required this.team1,
    required this.team2,
    required this.startTime,
    this.venue,
    this.description,
    this.status = 'scheduled',
    this.team1Score,
    this.team2Score,
    this.history = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sport': sport,
      'team1': team1.toJson(),
      'team2': team2.toJson(),
      'startTime': startTime.toIso8601String(),
      'venue': venue,
      'description': description,
      'status': status,
      'team1Score': team1Score,
      'team2Score': team2Score,
      'history': history.map((event) => event.toJson()).toList(),
    };
  }

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    List<HistoryEvent> historyList = [];
    if (json['history'] != null) {
      historyList = (json['history'] as List)
        .map((event) => HistoryEvent.fromJson(event))
        .toList();
    }
    
    // Handle sport field - can be string or populated object
    String sportValue = '';
    if (json['sport'] != null) {
      if (json['sport'] is String) {
        sportValue = json['sport'];
      } else if (json['sport'] is Map<String, dynamic>) {
        sportValue = json['sport']['name'] ?? '';
      }
    }
    
    return MatchModel(
      id: json['_id'] ?? json['id'] ?? '',
      sport: sportValue,
      team1: TeamModel.fromJson(json['team1'] ?? {}),
      team2: TeamModel.fromJson(json['team2'] ?? {}),
      startTime: json['startTime'] != null 
        ? DateTime.parse(json['startTime']) 
        : DateTime.now(),
      venue: json['venue'],
      description: json['description'],
      status: json['status'] ?? 'scheduled',
      team1Score: json['team1Score'],
      team2Score: json['team2Score'],
      history: historyList,
    );
  }

  MatchModel copyWith({
    String? id,
    String? sport,
    TeamModel? team1,
    TeamModel? team2,
    DateTime? startTime,
    String? venue,
    String? description,
    String? status,
    int? team1Score,
    int? team2Score,
    List<HistoryEvent>? history,
  }) {
    return MatchModel(
      id: id ?? this.id,
      sport: sport ?? this.sport,
      team1: team1 ?? this.team1,
      team2: team2 ?? this.team2,
      startTime: startTime ?? this.startTime,
      venue: venue ?? this.venue,
      description: description ?? this.description,
      status: status ?? this.status,
      team1Score: team1Score ?? this.team1Score,
      team2Score: team2Score ?? this.team2Score,
      history: history ?? this.history,
    );
  }
}

class HistoryEvent {
  final String event;
  final DateTime timestamp;

  HistoryEvent({
    required this.event,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'event': event,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory HistoryEvent.fromJson(Map<String, dynamic> json) {
    return HistoryEvent(
      event: json['event'] ?? '',
      timestamp: json['timestamp'] != null 
        ? DateTime.parse(json['timestamp']) 
        : DateTime.now(),
    );
  }
}