import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class HistoryService {

  Future<List<dynamic>> getMatchHistory(String matchId) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/history/$matchId/history'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List;
    } else {
      throw Exception('Failed to fetch match history');
    }
  }

  Future<void> addHistoryEvent(String matchId, String event) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/history/$matchId/history'),
      headers: ApiService.headers,
      body: jsonEncode({'event': event}),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to add history event');
    }
  }
}
