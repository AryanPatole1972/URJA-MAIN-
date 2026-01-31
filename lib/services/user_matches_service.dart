import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';
import 'api_service.dart';

class UserMatchesService {
  Future<List<MatchModel>> getAllMatches() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches'));
      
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

  Future<List<MatchModel>> getLiveMatches() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches/live'));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MatchModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load live matches');
      }
    } catch (e) {
      print('Error fetching live matches: $e');
      throw Exception('Failed to load live matches: $e');
    }
  }

  Future<List<MatchModel>> getMatchesBySport(String sportId) async {
    try {
      final matches = await getAllMatches();
      return matches.where((match) => match.sport == sportId).toList();
    } catch (e) {
      print('Error fetching matches by sport: $e');
      throw Exception('Failed to load matches by sport: $e');
    }
  }

  Future<List<MatchModel>> getMatchesByTeam(String teamId) async {
    try {
      final matches = await getAllMatches();
      return matches.where((match) => 
        match.team1.id == teamId || match.team2.id == teamId
      ).toList();
    } catch (e) {
      print('Error fetching matches by team: $e');
      throw Exception('Failed to load matches by team: $e');
    }
  }
}