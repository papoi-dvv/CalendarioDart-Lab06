import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/theme.dart';
import '../services/event_service.dart';
import 'package:intl/intl.dart';

class YearViewCalendar extends StatefulWidget {
  final List<EventCategory>? filteredCategories;

  const YearViewCalendar({super.key, this.filteredCategories});

  @override
  State<YearViewCalendar> createState() => _YearViewCalendarState();
}

class _YearViewCalendarState extends State<YearViewCalendar> {
  late int _selectedYear;
  late EventService _eventService;
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _selectedYear = DateTime.now().year;
    _eventService = EventService();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await _eventService.getEvents();
    setState(() {
      _events = events;
    });
  }

  int _getEventCountForMonth(int month) {
    return _events
        .where((event) {
          final isCorrectMonth = event.dateTime.month == month &&
              event.dateTime.year == _selectedYear;
          final matchesFilter = widget.filteredCategories == null ||
              widget.filteredCategories!.contains(event.category);
          return isCorrectMonth && matchesFilter;
        })
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.neonPurple, AppTheme.neonPink],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.neonYellow,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppTheme.neonGreen,
                      size: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedYear--;
                      });
                    },
                  ),
                  Text(
                    _selectedYear.toString(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.neonGreen,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.neonGreen,
                      size: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedYear++;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: List.generate(12, (index) {
                final month = index + 1;
                final eventCount = _getEventCountForMonth(month);
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: eventCount > 0
                          ? [
                              AppTheme.neonCyan.withOpacity(0.8),
                              AppTheme.neonBlue.withOpacity(0.8),
                            ]
                          : [
                              AppTheme.darkBg2,
                              AppTheme.darkBg,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: eventCount > 0
                          ? AppTheme.neonYellow
                          : AppTheme.neonGreen.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('MMMM', 'es_ES')
                                  .format(DateTime(_selectedYear, month))
                                  .toUpperCase(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: eventCount > 0
                                    ? Colors.white
                                    : AppTheme.neonGreen.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: eventCount > 0
                                    ? const LinearGradient(
                                        colors: [
                                          AppTheme.neonGreen,
                                          AppTheme.neonCyan,
                                        ],
                                      )
                                    : LinearGradient(
                                        colors: [
                                          AppTheme.neonPurple.withOpacity(0.3),
                                          AppTheme.neonBlue.withOpacity(0.3),
                                        ],
                                      ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: eventCount > 0
                                      ? AppTheme.neonYellow
                                      : AppTheme.neonGreen.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  eventCount.toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: eventCount > 0
                                        ? AppTheme.darkBg
                                        : AppTheme.neonGreen.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
