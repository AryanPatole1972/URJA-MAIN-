import 'package:flutter/material.dart';
import '../services/user_sports_service.dart';
import '../services/user_teams_service.dart';
import '../services/user_matches_service.dart';
import '../models/sport_model.dart';
import '../models/team_model.dart';
import '../models/match_model.dart';

class UserDataProvider with ChangeNotifier {
  final UserSportsService _sportsService = UserSportsService();
  final UserTeamsService _teamsService = UserTeamsService();
  final UserMatchesService _matchesService = UserMatchesService();

  List<SportModel> _sports = [];
  List<TeamModel> _teams = [];
  List<MatchModel> _matches = [];
  List<MatchModel> _liveMatches = [];
  
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<SportModel> get sports => _sports;
  List<TeamModel> get teams => _teams;
  List<MatchModel> get matches => _matches;
  List<MatchModel> get liveMatches => _liveMatches;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Load all data
  Future<void> loadAllData() async {
    await Future.wait([
      loadSports(),
      loadTeams(),
      loadMatches(),
      loadLiveMatches(),
    ]);
  }

  // Sports
  Future<void> loadSports() async {
    try {
      _setLoading(true);
      _setError(null);
      _sports = await _sportsService.getAllSports();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Teams
  Future<void> loadTeams() async {
    try {
      _setLoading(true);
      _setError(null);
      _teams = await _teamsService.getAllTeams();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<List<TeamModel>> getTeamsBySport(String sportId) async {
    try {
      return await _teamsService.getTeamsBySport(sportId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Matches
  Future<void> loadMatches() async {
    try {
      _setLoading(true);
      _setError(null);
      _matches = await _matchesService.getAllMatches();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadLiveMatches() async {
    try {
      _setLoading(true);
      _setError(null);
      _liveMatches = await _matchesService.getLiveMatches();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<List<MatchModel>> getMatchesBySport(String sportId) async {
    try {
      return await _matchesService.getMatchesBySport(sportId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  Future<List<MatchModel>> getMatchesByTeam(String teamId) async {
    try {
      return await _matchesService.getMatchesByTeam(teamId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Utility methods
  List<MatchModel> getUpcomingMatches() {
    return _matches.where((match) => match.status == 'scheduled').toList();
  }

  List<MatchModel> getCompletedMatches() {
    return _matches.where((match) => match.status == 'finished').toList();
  }

  SportModel? getSportById(String sportId) {
    try {
      return _sports.firstWhere((sport) => sport.id == sportId);
    } catch (e) {
      return null;
    }
  }

  TeamModel? getTeamById(String teamId) {
    try {
      return _teams.firstWhere((team) => team.id == teamId);
    } catch (e) {
      return null;
    }
  }
}