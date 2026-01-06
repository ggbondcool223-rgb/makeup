import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static final UserPreferences _instance = UserPreferences._internal();
  factory UserPreferences() => _instance;
  UserPreferences._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('UserPreferences not initialized. Call init() first.');
    }
    return _prefs!;
  }

  static const String _keyWeatherDisplay = 'weather_display_enabled';

  bool get weatherDisplayEnabled => prefs.getBool(_keyWeatherDisplay) ?? true;

  Future<bool> setWeatherDisplayEnabled(bool value) async {
    return await prefs.setBool(_keyWeatherDisplay, value);
  }

  Future<bool> clearAll() async {
    return await prefs.clear();
  }
}
