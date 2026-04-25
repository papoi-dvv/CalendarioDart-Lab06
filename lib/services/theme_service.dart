import 'package:shared_preferences/shared_preferences.dart';
import '../models/theme.dart';

class ThemeService {
  static final ThemeService _instance = ThemeService._internal();
  static const String _themeKey = 'app_theme';
  late SharedPreferences _prefs;

  factory ThemeService() {
    return _instance;
  }

  ThemeService._internal();

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<AppThemeMode> getTheme() async {
    final themeName = _prefs.getString(_themeKey) ?? 'light';
    return AppThemeMode.values.firstWhere(
      (e) => e.toString().split('.').last == themeName,
      orElse: () => AppThemeMode.light,
    );
  }

  Future<void> setTheme(AppThemeMode themeMode) async {
    await _prefs.setString(
      _themeKey,
      themeMode.toString().split('.').last,
    );
  }
}
