import 'package:flutter/material.dart';
import '../services/sports_service.dart';
import '../models/sport_model.dart';

class SportsProvider with ChangeNotifier {
  final SportsService _sportsService = SportsService();
  
  List<SportModel> _sports = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SportModel> get sports => _sports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> loadSports() async {
    try {
      _setLoading(true);
      _setError(null);
      
      _sports = await _sportsService.getAllSports();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addSport(SportModel sport) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _sportsService.createSport(sport);
      await loadSports(); // Refresh the list
      return true;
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