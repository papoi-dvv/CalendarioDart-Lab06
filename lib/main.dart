import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/event.dart';
import 'models/theme.dart' as app_theme;
import 'services/event_service.dart';
import 'services/theme_service.dart';
import 'services/notification_service.dart';
import 'widgets/week_view.dart';
import 'widgets/month_view.dart';
import 'widgets/year_view.dart';
import 'widgets/add_event_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('es_ES');
  await EventService().initialize();
  await ThemeService().initialize();
  await NotificationService().initialize();
  runApp(const MiCalendarioApp());
}

class MiCalendarioApp extends StatefulWidget {
  const MiCalendarioApp({super.key});

  @override
  State<MiCalendarioApp> createState() => _MiCalendarioAppState();
}

class _MiCalendarioAppState extends State<MiCalendarioApp> {
  late ThemeService _themeService;
  late app_theme.AppThemeMode _currentTheme;

  @override
  void initState() {
    super.initState();
    _themeService = ThemeService();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final theme = await _themeService.getTheme();
    setState(() {
      _currentTheme = theme;
    });
  }

  void _setTheme(app_theme.AppThemeMode themeMode) async {
    await _themeService.setTheme(themeMode);
    setState(() {
      _currentTheme = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Calendario',
      theme: app_theme.AppTheme.getTheme(_currentTheme),
      home: HomeScreen(onThemeChanged: _setTheme, currentTheme: _currentTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Function(app_theme.AppThemeMode) onThemeChanged;
  final app_theme.AppThemeMode currentTheme;

  const HomeScreen({
    super.key,
    required this.onThemeChanged,
    required this.currentTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentViewIndex = 0;
  List<EventCategory> _selectedCategories = EventCategory.values.toList();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final views = [
      WeekViewCalendar(filteredCategories: _selectedCategories),
      MonthViewCalendar(filteredCategories: _selectedCategories),
      YearViewCalendar(filteredCategories: _selectedCategories),
    ];

    final viewTitles = ['Semana', 'Mes', 'Año'];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [app_theme.AppTheme.neonGreen, app_theme.AppTheme.neonCyan],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '📅 ${viewTitles[_currentViewIndex]}',
            style: const TextStyle(
              color: app_theme.AppTheme.darkBg,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar categorías',
            onPressed: () {
              _showFilterDialog();
            },
          ),
          PopupMenuButton<app_theme.AppThemeMode>(
            onSelected: widget.onThemeChanged,
            itemBuilder: (BuildContext context) => <PopupMenuEntry<app_theme.AppThemeMode>>[
              PopupMenuItem(
                value: app_theme.AppThemeMode.light,
                child: const Text('☀️ Tema Claro'),
              ),
              PopupMenuItem(
                value: app_theme.AppThemeMode.dark,
                child: const Text('🌙 Tema Oscuro'),
              ),
              PopupMenuItem(
                value: app_theme.AppThemeMode.ocean,
                child: const Text('🌊 Tema Océano'),
              ),
            ],
          ),
        ],
      ),
      body: views[_currentViewIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentViewIndex,
        onTap: (index) {
          setState(() {
            _currentViewIndex = index;
          });
        },
        backgroundColor: app_theme.AppTheme.darkBg2,
        selectedItemColor: app_theme.AppTheme.neonGreen,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.date_range),
            label: 'Semana',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Mes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Año',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddEventDialog(
              selectedDate: DateTime.now(),
              onEventAdded: () {
                setState(() {});
              },
            ),
          );
        },
        tooltip: 'Agregar evento',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: app_theme.AppTheme.darkBg2,
        title: const Text(
          'Filtrar por categoría',
          style: TextStyle(color: app_theme.AppTheme.neonGreen),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: EventCategory.values.map((category) {
              return CheckboxListTile(
                activeColor: app_theme.AppTheme.neonGreen,
                checkColor: app_theme.AppTheme.darkBg,
                title: Text(
                  category.toString().split('.').last,
                  style: const TextStyle(color: Colors.white),
                ),
                value: _selectedCategories.contains(category),
                onChanged: (bool? value) {
                  setState(() {
                    if (value ?? false) {
                      _selectedCategories.add(category);
                    } else {
                      _selectedCategories.remove(category);
                    }
                  });
                  Navigator.pop(context);
                  _showFilterDialog();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedCategories = EventCategory.values.toList();
              });
              Navigator.pop(context);
            },
            child: const Text(
              'Mostrar todos',
              style: TextStyle(color: app_theme.AppTheme.neonCyan),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cerrar',
              style: TextStyle(color: app_theme.AppTheme.neonPink),
            ),
          ),
        ],
      ),
    );
  }
}