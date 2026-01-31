import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/team_model.dart';
import 'api_service.dart';

class UserTeamsService {
  Future<List<TeamModel>> getAllTeams() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/teams'));
      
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

  Future<List<TeamModel>> getTeamsBySport(String sportId) async {
    try {
      final teams = await getAllTeams();
      return teams.where((team) => team.sportId == sportId || team.sport == sportId).toList();
    } catch (e) {
      print('Error fetching teams by sport: $e');
      throw Exception('Failed to load teams by sport: $e');
    }
  }
}