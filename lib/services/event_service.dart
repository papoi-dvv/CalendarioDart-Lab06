import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';

class EventService {
  static final EventService _instance = EventService._internal();
  static const String _eventKey = 'calendar_events';
  late SharedPreferences _prefs;

  factory EventService() {
    return _instance;
  }

  EventService._internal();

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> addEvent(Event event) async {
    final events = await getEvents();
    events.add(event);
    await _saveEvents(events);
  }

  Future<void> updateEvent(Event event) async {
    final events = await getEvents();
    final index = events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      events[index] = event;
      await _saveEvents(events);
    }
  }

  Future<void> deleteEvent(String eventId) async {
    final events = await getEvents();
    events.removeWhere((e) => e.id == eventId);
    await _saveEvents(events);
  }

  Future<List<Event>> getEvents() async {
    final jsonString = _prefs.getString(_eventKey) ?? '[]';
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList.map((json) => Event.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<Event>> getEventsByDate(DateTime date) async {
    final events = await getEvents();
    return events
        .where((e) =>
            e.dateTime.year == date.year &&
            e.dateTime.month == date.month &&
            e.dateTime.day == date.day)
        .toList();
  }

  Future<List<Event>> getEventsByCategory(EventCategory category) async {
    final events = await getEvents();
    return events.where((e) => e.category == category).toList();
  }

  Future<List<Event>> getEventsByDateRange(DateTime start, DateTime end) async {
    final events = await getEvents();
    return events
        .where((e) => e.dateTime.isAfter(start) && e.dateTime.isBefore(end))
        .toList();
  }

  Future<void> _saveEvents(List<Event> events) async {
    final jsonList = events.map((e) => e.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs.setString(_eventKey, jsonString);
  }

  Future<void> clear() async {
    await _prefs.remove(_eventKey);
  }
}
