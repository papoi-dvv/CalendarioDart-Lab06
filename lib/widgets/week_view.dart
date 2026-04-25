import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../widgets/add_event_dialog.dart';

class WeekViewCalendar extends StatefulWidget {
  final List<EventCategory>? filteredCategories;

  const WeekViewCalendar({super.key, this.filteredCategories});

  @override
  State<WeekViewCalendar> createState() => _WeekViewCalendarState();
}

class _WeekViewCalendarState extends State<WeekViewCalendar> {
  late DateTime _focusedDay;
  late EventService _eventService;
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _eventService = EventService();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await _eventService.getEvents();
    setState(() {
      _events = events;
    });
  }

  List<Event> _getEventsForDay(DateTime day) {
    return _events.where((event) {
      final isSameDay = event.dateTime.year == day.year &&
          event.dateTime.month == day.month &&
          event.dateTime.day == day.day;
      final matchesFilter = widget.filteredCategories == null ||
          widget.filteredCategories!.contains(event.category);
      return isSameDay && matchesFilter;
    }).toList();
  }

  List<DateTime> _getWeekDays(DateTime focusedDay) {
    final first = focusedDay.subtract(Duration(days: focusedDay.weekday - 1));
    return List.generate(7, (index) => first.add(Duration(days: index)));
  }

  void _deleteEvent(String eventId) async {
    await _eventService.deleteEvent(eventId);
    await _loadEvents();
  }

  void _editEvent(Event event) {
    showDialog(
      context: context,
      builder: (context) => AddEventDialog(
        selectedDate: event.dateTime,
        existingEvent: event,
        onEventAdded: _loadEvents,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = _getWeekDays(_focusedDay);
    
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _focusedDay = _focusedDay.subtract(const Duration(days: 7));
                    });
                  },
                ),
                Text(
                  '${DateFormat('d MMM', 'es_ES').format(weekDays.first)} - ${DateFormat('d MMM yyyy', 'es_ES').format(weekDays.last)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      _focusedDay = _focusedDay.add(const Duration(days: 7));
                    });
                  },
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(7, (index) {
                final day = weekDays[index];
                final isToday = day.day == DateTime.now().day &&
                    day.month == DateTime.now().month &&
                    day.year == DateTime.now().year;
                final events = _getEventsForDay(day);

                return Container(
                  width: 160,
                  margin: const EdgeInsets.all(8),
                  child: Card(
                    elevation: 8,
                    color: isToday ? Colors.blue.shade900 : Colors.grey.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isToday 
                          ? const Color(0xFF00FF88) 
                          : const Color(0xFF00FFFF),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isToday
                                ? [const Color(0xFF00FF88), const Color(0xFF00FFAA)]
                                : [const Color(0xFF00FFFF), const Color(0xFF0088FF)],
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          padding: const EdgeInsets.all(12),
                          width: double.infinity,
                          child: Column(
                            children: [
                              Text(
                                DateFormat('EEE', 'es_ES').format(day).toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                day.day.toString(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: events.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Center(
                                    child: Text(
                                      'Sin eventos',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: events.length,
                                  padding: const EdgeInsets.all(6),
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, idx) {
                                    final event = events[idx];
                                    return GestureDetector(
                                      onLongPress: () {
                                        showModalBottomSheet(
                                          context: context,
                                          builder: (context) => Container(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                ListTile(
                                                  title: const Text('Editar'),
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    _editEvent(event);
                                                  },
                                                ),
                                                ListTile(
                                                  title: const Text('Eliminar'),
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    _deleteEvent(event.id);
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              const Color(0xFF FF006E).withOpacity(0.8),
                                              const Color(0xFF 8338EC).withOpacity(0.8),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFFFFBE0B),
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              event.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: Color(0xFFFFFFFF),
                                              ),
                                            ),
                                            Text(
                                              DateFormat('HH:mm')
                                                  .format(event.dateTime),
                                              style: const TextStyle(
                                                fontSize: 9,
                                                color: Color(0xFFFFBE0B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: SizedBox(
                            width: double.infinity,
                            height: 36,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00FF88),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AddEventDialog(
                                    selectedDate: day,
                                    onEventAdded: _loadEvents,
                                  ),
                                );
                              },
                              child: const Icon(Icons.add, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
