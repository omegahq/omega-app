import 'package:shared_preferences/shared_preferences.dart';

/// An in-memory SharedPreferences used while demo mode is on. Everything the
/// app stores locally (session log, scores, queue, games, check-ins, caches)
/// goes here instead of the real preferences, so demo mode neither reads the
/// user's data nor leaves anything behind. It is thrown away when demo mode
/// turns off or the app restarts.
class DemoPrefs implements SharedPreferences {
  DemoPrefs([Map<String, Object> seed = const {}]) : _m = {...seed};
  final Map<String, Object> _m;

  @override
  Set<String> getKeys() => _m.keys.toSet();
  @override
  Object? get(String key) => _m[key];
  @override
  bool? getBool(String key) => _m[key] as bool?;
  @override
  int? getInt(String key) => _m[key] as int?;
  @override
  double? getDouble(String key) => _m[key] as double?;
  @override
  String? getString(String key) => _m[key] as String?;
  @override
  List<String>? getStringList(String key) =>
      (_m[key] as List?)?.cast<String>();
  @override
  bool containsKey(String key) => _m.containsKey(key);

  Future<bool> _put(String key, Object value) async {
    _m[key] = value;
    return true;
  }

  @override
  Future<bool> setBool(String key, bool value) => _put(key, value);
  @override
  Future<bool> setInt(String key, int value) => _put(key, value);
  @override
  Future<bool> setDouble(String key, double value) => _put(key, value);
  @override
  Future<bool> setString(String key, String value) => _put(key, value);
  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _put(key, value);
  @override
  Future<bool> remove(String key) async {
    _m.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _m.clear();
    return true;
  }

  @override
  Future<void> reload() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
