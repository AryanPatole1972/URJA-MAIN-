import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sport_model.dart';
import 'api_service.dart';

class UserSportsService {
  Future<List<SportModel>> getAllSports() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/sports'));
      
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
}