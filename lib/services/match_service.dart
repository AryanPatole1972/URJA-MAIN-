import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';
import 'api_service.dart';

class MatchService {

  Future<List<MatchModel>> getAllMatches() async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((e) => MatchModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch matches');
    }
  }

  Future<MatchModel?> getMatchById(String id) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches/$id'));
    if (response.statusCode == 200) {
      return MatchModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<void> createMatch(MatchModel match) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/matches'),
      headers: ApiService.headers,
      body: jsonEncode(match.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create match');
    }
  }

  Future<void> updateScore(String matchId, String score) async {
    final response = await http.put(
      Uri.parse('${ApiService.baseUrl}/matches/$matchId/score'),
      headers: ApiService.headers,
      body: jsonEncode({'score': score}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update score');
    }
  }
}
