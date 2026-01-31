
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'api_service.dart';


class AuthService {
  String? _token;

  // Login
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/auth/login'),
        headers: ApiService.headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        return UserModel.fromJson(data['user']);
      } else {
        throw Exception(jsonDecode(response.body)['error']);
      }
    } catch (e) {
      print('Login error: $e');
      throw e;
    }
  }

  // Register
  Future<UserModel?> register(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/auth/register'),
        headers: ApiService.headers,
        body: jsonEncode({'email': email, 'password': password, 'name': name}),
      );
      if (response.statusCode == 201) {
        // After registration, login to get token and user
        return await login(email, password);
      } else {
        throw Exception(jsonDecode(response.body)['error']);
      }
    } catch (e) {
      print('Registration error: $e');
      throw e;
    }
  }

  // Sign out
  void signOut() {
    _token = null;
  }

  // Get current token
  String? get token => _token;
}
