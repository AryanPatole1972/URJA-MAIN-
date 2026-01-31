import 'package:flutter/material.dart';
import '../services/live_score_service.dart';
import 'dart:async';

class LiveScoreProvider with ChangeNotifier {
  final LiveScoreService _liveScoreService = LiveScoreService();
  
  Map<String, String> _liveScores = {};
  Map<String, StreamSubscription> _subscriptions = {};
  bool _isLoading = false;
  String? _errorMessage;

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

  // Subscribe to live scores for a specific match
  void subscribeToMatchScore(String matchId) {
    if (_subscriptions.containsKey(matchId)) {
      return; // Already subscribed
    }

    try {
      _subscriptions[matchId] = _liveScoreService
          .getLiveScore(matchId)
          .listen(
            (score) {
              if (score != null) {
                _liveScores[matchId] = score;
                notifyListeners();
              }
            },
            onError: (error) {
              _setError('Error listening to live score: $error');
            },
          );
    } catch (e) {
      _setError('Failed to subscribe to live scores: $e');
    }
  }

  // Unsubscribe from live scores for a specific match
  void unsubscribeFromMatchScore(String matchId) {
    _subscriptions[matchId]?.cancel();
    _subscriptions.remove(matchId);
    _liveScores.remove(matchId);
    notifyListeners();
  }

  // Subscribe to all live scores
  void subscribeToAllLiveScores() {
    try {
      _setLoading(true);
      _setError(null);

      _subscriptions['all'] = _liveScoreService
          .getAllLiveScores()
          .listen(
            (scores) {
              _liveScores = scores;
              notifyListeners();
              _setLoading(false);
            },
            onError: (error) {
              _setError('Error listening to all live scores: $error');
              _setLoading(false);
            },
          );
    } catch (e) {
      _setError('Failed to subscribe to all live scores: $e');
      _setLoading(false);
    }
  }

  // Update live score (for admin users)
  Future<bool> updateLiveScore(String matchId, String score) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _liveScoreService.updateLiveScore(matchId, score);
      return true;
    } catch (e) {
      _setError('Failed to update live score: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get live score for a specific match
  String? getLiveScoreForMatch(String matchId) {
    return _liveScores[matchId];
  }

  void clearError() {
    _setError(null);
  }

  @override
  void dispose() {
    // Cancel all subscriptions when provider is disposed
    for (var subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}