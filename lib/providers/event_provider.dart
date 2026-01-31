import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';

class EventProvider with ChangeNotifier {
  final EventService _eventService = EventService();
  
  List<EventModel> _events = [];
  List<EventModel> _userEvents = [];
  List<EventModel> _filteredEvents = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'all';
  String _searchQuery = '';

  List<EventModel> get events => _filteredEvents.isEmpty && _searchQuery.isEmpty 
      ? _events : _filteredEvents;
  List<EventModel> get userEvents => _userEvents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<String> get categories => [
    'all',
    'sports'
  ];

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> loadEvents() async {
    try {
      _setLoading(true);
      _setError(null);
      
      final events = await _eventService.getAllEvents();
      _events = events;
      _filterEvents();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserEvents(String userId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      _userEvents = await _eventService.getUserRegisteredEvents(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _filterEvents();
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _filterEvents();
    notifyListeners();
  }

  void searchEvents(String query) {
    _searchQuery = query;
    _filterAndSearchEvents();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _filterAndSearchEvents();
    notifyListeners();
  }

  void _filterEvents() {
    if (_selectedCategory == 'all') {
      _filteredEvents = _events;
    } else {
      _filteredEvents = _events
          .where((event) => event.category == _selectedCategory)
          .toList();
    }
  }

  Future<void> _filterAndSearchEvents() async {
    if (_searchQuery.isEmpty) {
      _filterEvents();
      return;
    }

    try {
      List<EventModel> searchResults = await _eventService.searchEvents(_searchQuery);
      
      if (_selectedCategory == 'all') {
        _filteredEvents = searchResults;
      } else {
        _filteredEvents = searchResults
            .where((event) => event.category == _selectedCategory)
            .toList();
      }
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<bool> registerForEvent(String eventId, String userId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      bool success = await _eventService.registerForEvent(eventId, userId);
      if (success) {
        // Refresh events to get updated participant count
        await loadEvents();
      }
      return success;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> unregisterFromEvent(String eventId, String userId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      bool success = await _eventService.unregisterFromEvent(eventId, userId);
      if (success) {
        // Refresh events to get updated participant count
        await loadEvents();
        await loadUserEvents(userId);
      }
      return success;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createEvent({
    required String title,
    required String description,
    required String category,
    required DateTime startDate,
    required DateTime endDate,
    required String venue,
    required List<String> organizers,
    required int maxParticipants,
    double? registrationFee,
  }) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final event = EventModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        category: category,
        startDate: startDate,
        endDate: endDate,
        venue: venue,
        organizers: organizers,
        maxParticipants: maxParticipants,
        registrationFee: registrationFee,
        createdAt: DateTime.now(),
      );
      
      await _eventService.createEvent(event);
      await loadEvents();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateEvent(EventModel event) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _eventService.updateEvent(event);
      await loadEvents();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteEvent(String eventId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _eventService.deleteEvent(eventId);
      await loadEvents();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  bool isUserRegistered(String eventId, String userId) {
    EventModel? event = _events.firstWhere(
      (e) => e.id == eventId,
      orElse: () => EventModel(
        id: '',
        title: '',
        description: '',
        category: '',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        venue: '',
        organizers: [],
        createdAt: DateTime.now(),
      ),
    );
    
    if (event.id.isEmpty) return false;
    return event.registeredUsers.contains(userId);
  }

  void clearError() {
    _setError(null);
  }

  void clearSearch() {
    _searchQuery = '';
    _filterEvents();
    notifyListeners();
  }
}
