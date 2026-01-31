import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sport_model.dart';
import 'api_service.dart';

class SportsService {

  Future<List<SportModel>> getAllSports() async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/sports'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((e) => SportModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch sports');
    }
  }

  Future<void> createSport(SportModel sport) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/sports'),
      headers: ApiService.headers,
      body: jsonEncode(sport.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create sport');
    }
  }
}
