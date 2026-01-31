import 'package:flutter/material.dart';
import '../services/history_service.dart';

class HistoryProvider with ChangeNotifier {
  final HistoryService _historyService = HistoryService();
  
  List<dynamic> _matchHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get matchHistory => _matchHistory;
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

  Future<void> loadMatchHistory(String matchId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      _matchHistory = await _historyService.getMatchHistory(matchId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addHistoryEvent(String matchId, String event) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _historyService.addHistoryEvent(matchId, event);
      await loadMatchHistory(matchId); // Refresh the list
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