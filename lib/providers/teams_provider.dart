import 'package:flutter/material.dart';
import '../services/team_service.dart';
import '../models/team_model.dart';

class TeamsProvider with ChangeNotifier {
  final TeamService _teamService = TeamService();
  
  List<TeamModel> _teams = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TeamModel> get teams => _teams;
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

  Future<void> loadTeams() async {
    try {
      _setLoading(true);
      _setError(null);
      
      _teams = await _teamService.getAllTeams();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<TeamModel?> getTeamById(String id) async {
    try {
      return await _teamService.getTeamById(id);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> addTeam(TeamModel team) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _teamService.createTeam(team);
      await loadTeams(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  void clearError() {
    _setError(null);
  }
}