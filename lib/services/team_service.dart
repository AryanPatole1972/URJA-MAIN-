import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/team_model.dart';
import 'api_service.dart';

class TeamService {

  Future<List<TeamModel>> getAllTeams() async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/teams'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((e) => TeamModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch teams');
    }
  }

  Future<TeamModel?> getTeamById(String id) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/teams/$id'));
    if (response.statusCode == 200) {
      return TeamModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<void> createTeam(TeamModel team) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/teams'),
      headers: ApiService.headers,
      body: jsonEncode(team.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create team');
    }
  }
}
