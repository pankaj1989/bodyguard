import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  static late SharedPreferences _sharedPrefs;

  factory SharedPrefs() => SharedPrefs._internal();

  SharedPrefs._internal();

  Future<void> init() async {
    _sharedPrefs = await SharedPreferences.getInstance();
  }

  String getValue(String key) {
    return _sharedPrefs.getString(key) ?? '';
  }

  void putValue(String key, String value) {
    _sharedPrefs.setString(key, value);
  }

  List<String> getListValue(String key) {
    return _sharedPrefs.getStringList(key) ?? [];
  }

  void putListValue(String key, List<String> value) {
    _sharedPrefs.setStringList(key, value);
  }

  void putBoolValue(String key, bool value) {
    _sharedPrefs.setBool(key, value);
  }

  bool getBoolValue(String key) {
    return _sharedPrefs.getBool(key) ?? false;
  }

  void clearPref() async {
    await _sharedPrefs.clear();
  }
}
