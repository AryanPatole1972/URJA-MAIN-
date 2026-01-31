
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';
import 'api_service.dart';


class EventService {


  // Create event
  Future<void> createEvent(EventModel event) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/matches'),
        headers: ApiService.headers,
        body: jsonEncode(event.toJson()),
      );
      if (response.statusCode != 201) {
        throw Exception(jsonDecode(response.body)['error']);
      }
    } catch (e) {
      print('Create event error: $e');
      throw e;
    }
  }


  // Get all events
  Future<List<EventModel>> getAllEvents() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        return data.map((e) => EventModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to fetch events');
      }
    } catch (e) {
      print('Get all events error: $e');
      throw e;
    }
  }


  // Get events by category
  Future<List<EventModel>> getEventsByCategory(String category) async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches?category=$category'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        return data.map((e) => EventModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to fetch events by category');
      }
    } catch (e) {
      print('Get events by category error: $e');
      throw e;
    }
  }


  // Get event by ID
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches/$eventId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EventModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Get event error: $e');
      throw e;
    }
  }


  // Update event
  Future<void> updateEvent(EventModel event) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/matches/${event.id}'),
        headers: ApiService.headers,
        body: jsonEncode(event.toJson()),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update event');
      }
    } catch (e) {
      print('Update event error: $e');
      throw e;
    }
  }


  // Delete event
  Future<void> deleteEvent(String eventId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiService.baseUrl}/matches/$eventId'));
      if (response.statusCode != 200) {
        throw Exception('Failed to delete event');
      }
    } catch (e) {
      print('Delete event error: $e');
      throw e;
    }
  }


  // Register for event
  Future<bool> registerForEvent(String eventId, String userId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/matches/$eventId/register'),
        headers: ApiService.headers,
        body: jsonEncode({'userId': userId}),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(jsonDecode(response.body)['error']);
      }
    } catch (e) {
      print('Register for event error: $e');
      throw e;
    }
  }


  // Unregister from event
  Future<bool> unregisterFromEvent(String eventId, String userId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/matches/$eventId/unregister'),
        headers: ApiService.headers,
        body: jsonEncode({'userId': userId}),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(jsonDecode(response.body)['error']);
      }
    } catch (e) {
      print('Unregister from event error: $e');
      throw e;
    }
  }


  // Get user's registered events
  Future<List<EventModel>> getUserRegisteredEvents(String userId) async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches?userId=$userId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        return data.map((e) => EventModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to fetch user registered events');
      }
    } catch (e) {
      print('Get user registered events error: $e');
      throw e;
    }
  }


  // Search events
  Future<List<EventModel>> searchEvents(String query) async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/matches?search=$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        return data.map((e) => EventModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to search events');
      }
    } catch (e) {
      print('Search events error: $e');
      throw e;
    }
  }
}
