import 'package:flutter/material.dart';
import '../services/match_service.dart';
import '../models/match_model.dart';
import '../services/live_score_service.dart';

class MatchesProvider with ChangeNotifier {
  final MatchService _matchService = MatchService();
  final LiveScoreService _liveScoreService = LiveScoreService();
  
  List<MatchModel> _matches = [];
  Map<String, String> _liveScores = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<MatchModel> get matches => _matches;
  Map<String, String> get liveScores => _liveScores;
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

  Future<void> loadMatches() async {
    try {
      _setLoading(true);
      _setError(null);
      
      _matches = await _matchService.getAllMatches();
      notifyListeners();
      
      // Set up live score listener
      _liveScoreService.getAllLiveScores().listen((scores) {
        _liveScores = scores;
        notifyListeners();
      });
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<MatchModel?> getMatchById(String id) async {
    try {
      return await _matchService.getMatchById(id);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> addMatch(MatchModel match) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _matchService.createMatch(match);
      await loadMatches(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  Future<bool> updateScore(String matchId, String score) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _matchService.updateScore(matchId, score);
      // Also update the real-time score
      await _liveScoreService.updateLiveScore(matchId, score);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  Stream<String?> getLiveScore(String matchId) {
    return _liveScoreService.getLiveScore(matchId);
  }
  
  void clearError() {
    _setError(null);
  }
}