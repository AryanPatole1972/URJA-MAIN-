import 'package:flutter/material.dart';
import '../models/admin_model.dart';
import '../models/sport_model.dart';
import '../models/team_model.dart';
import '../models/match_model.dart';
import '../services/admin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminProvider with ChangeNotifier {
  final AdminService _adminService = AdminService();
  
  AdminModel? _admin;
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  // Sports data
  List<SportModel> _sports = [];
  List<TeamModel> _teams = [];
  List<MatchModel> _matches = [];
  List<MatchModel> _activeMatches = [];
  Map<String, dynamic> _dashboardStats = {};

  // Getters
  AdminModel? get admin => _admin;
  AdminModel? get currentAdmin => _admin;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _admin != null;
  
  List<SportModel> get sports => _sports;
  List<TeamModel> get teams => _teams;
  List<MatchModel> get matches => _matches;
  List<MatchModel> get activeMatches => _activeMatches;
  Map<String, dynamic> get dashboardStats => _dashboardStats;

  AdminProvider() {
    _loadAuthState();
  }

  // Authentication Methods
  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('admin_token');
    if (_token != null) {
      final adminData = prefs.getString('admin_data');
      if (adminData != null) {
        _admin = AdminModel.fromJson(Map<String, dynamic>.from(
          Map.castFrom(Map.from(Map<String, dynamic>.from(
            Map.castFrom(Map<String, dynamic>.from({
              'id': prefs.getString('admin_id') ?? '',
              'name': prefs.getString('admin_name') ?? '',
              'email': prefs.getString('admin_email') ?? '',
              'role': prefs.getString('admin_role') ?? 'moderator',
            }))
          )))
        ));
        notifyListeners();
      }
    }
  }

  Future<void> _saveAuthState(AdminModel admin, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', token);
    await prefs.setString('admin_id', admin.id);
    await prefs.setString('admin_name', admin.name);
    await prefs.setString('admin_email', admin.email);
    await prefs.setString('admin_role', admin.role);
  }

  Future<void> _clearAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    await prefs.remove('admin_id');
    await prefs.remove('admin_name');
    await prefs.remove('admin_email');
    await prefs.remove('admin_role');
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final result = await _adminService.adminLogin(email, password);
      if (result['success'] == true) {
        final adminData = result['admin'];
        final token = result['token'];
        
        if (adminData != null && adminData is AdminModel) {
          _admin = adminData;
          _token = token;
          await _saveAuthState(_admin!, _token!);
          notifyListeners();
          return true;
        } else {
          _setError('Invalid admin data received');
          return false;
        }
      } else {
        _setError(result['message'] ?? 'Login failed');
        return false;
      }
    } catch (e) {
      print('AdminProvider login error: $e');
      _setError('Login error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      _setLoading(true);
      _admin = null;
      _token = null;
      await _clearAuthState();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Sports Management
  Future<void> getSports() async {
    await loadSports();
  }

  Future<void> loadSports() async {
    try {
      _setLoading(true);
      _setError(null);
      _sports = await _adminService.getAllSports();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createSport(String name, String category, String? description) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final sport = SportModel(
        id: '',
        name: name,
        description: description ?? '',
        category: category,
      );
      
      final success = await _adminService.createSport(sport);
      if (success) {
        await loadSports(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateSport(String id, String name, String category, String? description) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final sport = SportModel(
        id: id,
        name: name,
        description: description ?? '',
        category: category,
      );
      
      final success = await _adminService.updateSport(sport);
      if (success) {
        await loadSports(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addSport(SportModel sport) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.createSport(sport);
      if (success) {
        await loadSports(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteSport(String sportId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.deleteSport(sportId);
      if (success) {
        await loadSports(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Teams Management
  Future<void> getTeams() async {
    await loadTeams();
  }

  Future<void> loadTeams() async {
    try {
      _setLoading(true);
      _setError(null);
      _teams = await _adminService.getAllTeams();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createTeam(String name, String sportId, String? captain, String? description) async {
    try {
      _setLoading(true);
      _setError(null);
      
      // Find sport name for the given sportId
      final sport = _sports.firstWhere((s) => s.id == sportId, orElse: () => SportModel(id: '', name: '', description: ''));
      
      final team = TeamModel(
        id: '',
        name: name,
        sport: sport.name,
        sportId: sportId,
        captain: captain,
        description: description,
        players: [],
      );
      
      final success = await _adminService.createTeam(team);
      if (success) {
        await loadTeams(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTeam(String id, String name, String sportId, String? captain, String? description) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final team = TeamModel(
        id: id,
        name: name,
        sport: sportId,
        captain: captain,
        description: description,
        players: [],
      );
      
      final success = await _adminService.updateTeam(team);
      if (success) {
        await loadTeams(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addTeam(TeamModel team) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.createTeam(team);
      if (success) {
        await loadTeams(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTeam(String teamId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.deleteTeam(teamId);
      if (success) {
        await loadTeams(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Matches Management
  Future<void> getMatches() async {
    await loadMatches();
  }

  Future<void> getActiveMatches() async {
    try {
      _setLoading(true);
      _setError(null);
      _activeMatches = await _adminService.getActiveMatches();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMatches() async {
    try {
      _setLoading(true);
      _setError(null);
      _matches = await _adminService.getAllMatches();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createMatch(String sportId, String team1Id, String team2Id, DateTime startTime, String? venue, String? description) async {
    try {
      _setLoading(true);
      _setError(null);
      
      // Find sport name for the given sportId
      final sport = _sports.firstWhere((s) => s.id == sportId, orElse: () => SportModel(id: '', name: 'Unknown Sport', description: ''));
      
      // Find team objects by their IDs and ensure they have the correct sportId
      final team1 = _teams.firstWhere((t) => t.id == team1Id, orElse: () => TeamModel(id: team1Id, name: 'Unknown Team 1', sport: sport.name, sportId: sportId, players: []));
      final team2 = _teams.firstWhere((t) => t.id == team2Id, orElse: () => TeamModel(id: team2Id, name: 'Unknown Team 2', sport: sport.name, sportId: sportId, players: []));
      
      // Create team objects with proper sportId for the service
      final team1WithSportId = team1.copyWith(sportId: sportId, sport: sport.name);
      final team2WithSportId = team2.copyWith(sportId: sportId, sport: sport.name);
      
      final match = MatchModel(
        id: '',
        sport: sport.name,
        team1: team1WithSportId,
        team2: team2WithSportId,
        startTime: startTime,
        venue: venue,
        description: description,
        status: 'scheduled',
        team1Score: 0,
        team2Score: 0,
        history: [],
      );
      
      final success = await _adminService.createMatch(match);
      if (success) {
        await loadMatches(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addMatch(MatchModel match) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.createMatch(match);
      if (success) {
        await loadMatches(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateMatch(MatchModel match) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.updateMatch(match);
      if (success) {
        await loadMatches(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteMatch(String matchId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.deleteMatch(matchId);
      if (success) {
        await loadMatches(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Live Score Updates
  Future<bool> updateLiveScore(String matchId, int team1Score, int team2Score) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.updateLiveScore(matchId, team1Score.toString(), team2Score.toString());
      if (success) {
        await getActiveMatches(); // Refresh active matches
        await loadMatches(); // Refresh all matches
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateMatchStatus(String matchId, String status) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final success = await _adminService.updateMatchStatus(matchId, status);
      if (success) {
        await getActiveMatches(); // Refresh active matches
        await loadMatches(); // Refresh all matches
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Dashboard
  Future<void> getDashboardStats() async {
    await loadDashboardStats();
  }

  // Dashboard
  Future<void> loadDashboardStats() async {
    try {
      _setLoading(true);
      _setError(null);
      _dashboardStats = await _adminService.getDashboardStats();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}