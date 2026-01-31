import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin_model.dart';
import '../models/sport_model.dart';
import '../models/team_model.dart';
import '../models/match_model.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminService {
  // Get authenticated headers with token
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('admin_token');
    
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  // Admin Authentication
  Future<Map<String, dynamic>> adminLogin(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/admin/login'),
        headers: ApiService.headers,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        // Ensure admin data exists and is properly formatted
        final adminData = data['admin'];
        if (adminData == null) {
          return {'success': false, 'message': 'Invalid response format'};
        }
        
        return {
          'success': true, 
          'admin': AdminModel.fromJson(adminData is Map<String, dynamic> ? adminData : {}),
          'token': data['token'] ?? ''
        };
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      print('Admin login error: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Live Score Management
  Future<bool> updateLiveScore(String matchId, String team1Score, String team2Score) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/admin/matches/$matchId/live-score'),
        headers: ApiService.headers,
        body: jsonEncode({
          'team1Score': int.tryParse(team1Score) ?? 0,
          'team2Score': int.tryParse(team2Score) ?? 0,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update live score error: $e');
      return false;
    }
  }

  Future<bool> updateMatchStatus(String matchId, String status) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/admin/matches/$matchId/status'),
        headers: ApiService.headers,
        body: jsonEncode({
          'status': status,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update match status error: $e');
      return false;
    }
  }

  Future<List<MatchModel>> getActiveMatches() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/admin/matches/active'),
        headers: ApiService.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MatchModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load active matches');
      }
    } catch (e) {
      print('Error fetching active matches: $e');
      throw Exception('Failed to load active matches: $e');
    }
  }

  // Sports Management
  Future<List<SportModel>> getAllSports() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/admin/sports'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => SportModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load sports');
      }
    } catch (e) {
      print('Error fetching sports: $e');
      throw Exception('Failed to load sports: $e');
    }
  }

  Future<bool> createSport(SportModel sport) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/admin/sports'),
        headers: headers,
        body: jsonEncode(sport.toJson()),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error creating sport: $e');
      return false;
    }
  }

  Future<bool> updateSport(SportModel sport) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/admin/sports/${sport.id}'),
        headers: ApiService.headers,
        body: jsonEncode(sport.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating sport: $e');
      return false;
    }
  }

  Future<bool> deleteSport(String sportId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/admin/sports/$sportId'),
        headers: ApiService.headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting sport: $e');
      return false;
    }
  }

  // Team Management
  Future<List<TeamModel>> getAllTeams() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/admin/teams'),
        headers: ApiService.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => TeamModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load teams');
      }
    } catch (e) {
      print('Error fetching teams: $e');
      throw Exception('Failed to load teams: $e');
    }
  }

  Future<bool> createTeam(TeamModel team) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/admin/teams'),
        headers: ApiService.headers,
        body: jsonEncode(team.toJson()),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error creating team: $e');
      return false;
    }
  }

  Future<bool> updateTeam(TeamModel team) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/admin/teams/${team.id}'),
        headers: ApiService.headers,
        body: jsonEncode(team.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating team: $e');
      return false;
    }
  }

  Future<bool> deleteTeam(String teamId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/admin/teams/$teamId'),
        headers: ApiService.headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting team: $e');
      return false;
    }
  }

  // Match Management
  Future<List<MatchModel>> getAllMatches() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/admin/matches'),
        headers: ApiService.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MatchModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load matches');
      }
    } catch (e) {
      print('Error fetching matches: $e');
      throw Exception('Failed to load matches: $e');
    }
  }

  Future<bool> createMatch(MatchModel match) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/admin/matches'),
        headers: ApiService.headers,
        body: jsonEncode(match.toJson()),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error creating match: $e');
      return false;
    }
  }

  Future<bool> updateMatch(MatchModel match) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/admin/matches/${match.id}'),
        headers: ApiService.headers,
        body: jsonEncode(match.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating match: $e');
      return false;
    }
  }

  Future<bool> deleteMatch(String matchId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/admin/matches/$matchId'),
        headers: ApiService.headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting match: $e');
      return false;
    }
  }

  // Dashboard Analytics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/admin/dashboard/stats'),
        headers: ApiService.headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load dashboard stats');
      }
    } catch (e) {
      print('Error fetching dashboard stats: $e');
      throw Exception('Failed to load dashboard stats: $e');
    }
  }
}