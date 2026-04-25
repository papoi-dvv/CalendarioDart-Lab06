import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/event.dart';
import '../models/theme.dart';
import '../services/event_service.dart';
import '../widgets/add_event_dialog.dart';

class MonthViewCalendar extends StatefulWidget {
  final List<EventCategory>? filteredCategories;

  const MonthViewCalendar({super.key, this.filteredCategories});

  @override
  State<MonthViewCalendar> createState() => _MonthViewCalendarState();
}

class _MonthViewCalendarState extends State<MonthViewCalendar> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  late EventService _eventService;
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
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
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: AppTheme.darkBg2,
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {},
              locale: 'es_ES',
              eventLoader: _getEventsForDay,
              calendarStyle: CalendarStyle(
                markersMaxCount: 3,
                markerDecoration: const BoxDecoration(
                  color: AppTheme.neonGreen,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppTheme.neonPurple,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppTheme.neonCyan.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                defaultTextStyle: const TextStyle(color: Colors.white),
                weekendTextStyle: const TextStyle(color: AppTheme.neonPink),
                outsideTextStyle: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: const TextStyle(
                  color: AppTheme.neonCyan,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                leftChevronIcon: const Icon(
                  Icons.chevron_left,
                  color: AppTheme.neonGreen,
                ),
                rightChevronIcon: const Icon(
                  Icons.chevron_right,
                  color: AppTheme.neonGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.neonPurple, AppTheme.neonPink],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Eventos del ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 300,
                  child: (_getEventsForDay(_selectedDay).isEmpty)
                      ? const Center(
                          child: Text(
                            'Sin eventos este día',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _getEventsForDay(_selectedDay).length,
                          itemBuilder: (context, index) {
                            final event =
                                _getEventsForDay(_selectedDay)[index];
                            return GestureDetector(
                              onLongPress: () {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => Container(
                                    decoration: BoxDecoration(
                                      color: AppTheme.darkBg2,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          title: const Text(
                                            'Editar',
                                            style: TextStyle(
                                              color: AppTheme.neonGreen,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _editEvent(event);
                                          },
                                        ),
                                        ListTile(
                                          title: const Text(
                                            'Eliminar',
                                            style: TextStyle(
                                              color: AppTheme.neonPink,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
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
                                  vertical: 8,
                                ),
                                padding: const EdgeInsets.all(12.0),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.neonPurple.withOpacity(0.8),
                                      AppTheme.neonBlue.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.neonYellow,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            event.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: AppTheme.neonGreen,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                AppTheme.neonYellow.withOpacity(0.2),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: AppTheme.neonYellow,
                                            ),
                                          ),
                                          child: Text(
                                            event.category
                                                .toString()
                                                .split('.')
                                                .last,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.neonYellow,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      event.description,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${event.dateTime.hour.toString().padLeft(2, '0')}:${event.dateTime.minute.toString().padLeft(2, '0')} - ${(event.dateTime.add(event.duration).hour).toString().padLeft(2, '0')}:${(event.dateTime.add(event.duration).minute).toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        color: AppTheme.neonCyan,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.neonGreen,
                      foregroundColor: AppTheme.darkBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AddEventDialog(
                          selectedDate: _selectedDay,
                          onEventAdded: _loadEvents,
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo Evento'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
