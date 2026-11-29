import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static const _k = 'api_token';

  static Future<void> saveToken(String t) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_k, t);
  }

  static Future<String?> getToken() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_k);
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_k);
  }
}
