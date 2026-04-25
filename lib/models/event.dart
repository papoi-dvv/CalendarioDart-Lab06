import 'package:uuid/uuid.dart';

enum EventCategory {
  work,
  personal,
  health,
  education,
  other
}

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final Duration duration;
  final EventCategory category;
  final bool hasReminder;
  final int reminderMinutesBefore;

  Event({
    String? id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.duration,
    required this.category,
    this.hasReminder = false,
    this.reminderMinutesBefore = 15,
  }) : id = id ?? const Uuid().v4();

  Event copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    Duration? duration,
    EventCategory? category,
    bool? hasReminder,
    int? reminderMinutesBefore,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      duration: duration ?? this.duration,
      category: category ?? this.category,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'duration': duration.inMinutes,
      'category': category.toString().split('.').last,
      'hasReminder': hasReminder,
      'reminderMinutesBefore': reminderMinutesBefore,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      duration: Duration(minutes: json['duration'] as int),
      category: EventCategory.values.firstWhere(
        (e) => e.toString().split('.').last == json['category'],
      ),
      hasReminder: json['hasReminder'] as bool? ?? false,
      reminderMinutesBefore: json['reminderMinutesBefore'] as int? ?? 15,
    );
  }
}
