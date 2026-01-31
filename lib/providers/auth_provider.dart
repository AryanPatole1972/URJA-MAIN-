import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  UserModel? get userModel => _userModel;
  UserModel? get currentUserModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  bool get isAuthenticated => _token != null;

  AuthProvider() {
    _loadAuthState();
  }

  // Initialize auth state - public method for external calls
  Future<void> initializeAuth() async {
    await _loadAuthState();
  }

  // Initialize auth state from shared preferences
  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token != null) {
      _userModel = UserModel.fromJson({
        'email': prefs.getString('user_email') ?? '',
        'name': prefs.getString('user_name') ?? '',
        'id': prefs.getString('user_id') ?? '',
        'role': prefs.getString('user_role') ?? 'user',
      });
      notifyListeners();
    }
  }

  // Save auth state to shared preferences
  Future<void> _saveAuthState(UserModel user, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_id', user.id);
    await prefs.setString('user_role', user.role);
  }

  // Clear auth state from shared preferences
  Future<void> _clearAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('user_id');
    await prefs.remove('user_role');
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final user = await _authService.login(email, password);
      if (user != null) {
        _userModel = user;
        _token = _authService.token;
        await _saveAuthState(user, _token!);
        notifyListeners();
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

  Future<UserModel?> signInWithEmailAndPassword(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final user = await _authService.login(email, password);
      if (user != null) {
        _userModel = user;
        _token = _authService.token;
        await _saveAuthState(user, _token!);
        notifyListeners();
      }
      return user;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final user = await _authService.register(email, password, name);
      if (user != null) {
        _userModel = user;
        _token = _authService.token;
        await _saveAuthState(user, _token!);
        notifyListeners();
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

  Future<UserModel?> registerWithEmailAndPassword(String email, String password, String name, String role) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final user = await _authService.register(email, password, name);
      if (user != null) {
        _userModel = user;
        _token = _authService.token;
        await _saveAuthState(user, _token!);
        notifyListeners();
      }
      return user;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);
      
      _authService.signOut();
      _token = null;
      _userModel = null;
      await _clearAuthState();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      
      // TODO: Implement password reset with backend
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    try {
      _setLoading(true);
      _setError(null);
      
      // TODO: Implement user profile update with backend API
      _userModel = updatedUser;
      await _saveAuthState(updatedUser, _token!);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfileImage(String imageUrl) async {
    try {
      _setLoading(true);
      _setError(null);
      
      if (_userModel != null) {
        // TODO: Implement profile image update with backend API
        _userModel = _userModel!.copyWith(profileImage: imageUrl);
        await _saveAuthState(_userModel!, _token!);
        notifyListeners();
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

  void clearError() {
    _setError(null);
  }
}
