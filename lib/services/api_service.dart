import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:edu_platform_app/models.dart';

class ApiService {
  // ⚠️ আপনার domain অনুযায়ী বদলান (https না চললে http ব্যবহার করুন)
  static const String base = 'https://rishavdasai26.liveblog365.com/edu-platform/api.php';

  static Map<String, String> _headers(String? token) {
    final h = {'Content-Type': 'application/json'};
    if (token != null) h['Authorization'] = 'Bearer $token';
    return h;
  }

  static dynamic _handle(http.Response res) {
    final data = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      final msg = (data is Map && data['error'] != null) ? data['error'] : 'Request failed (${res.statusCode})';
      throw Exception(msg);
    }
    return data;
  }

  static Future<Map<String, dynamic>> _post(String action, Map<String, dynamic> body, {String? token}) async {
    final res = await http.post(Uri.parse('$base?action=$action'),
        headers: _headers(token), body: jsonEncode(body));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> _get(String action, {String? token, String params = ''}) async {
    final res = await http.get(Uri.parse('$base?action=$action$params'), headers: _headers(token));
    return _handle(res);
  }

  static Future<User> login(String email, String password) async {
    final d = await _post('login', {'email': email, 'password': password});
    return User.fromJson(d['user']);
  }

  static Future<User> register(String name, String email, String password, String role) async {
    final d = await _post('register', {'name': name, 'email': email, 'password': password, 'role': role});
    return User.fromJson(d['user']);
  }

  static Future<User> me(String token) async {
    final d = await _get('me', token: token);
    return User.fromJson(d['user']);
  }

  static Future<List<ClassItem>> classes(String token) async {
    final d = await _get('classes', token: token);
    return (d['classes'] as List).map((e) => ClassItem.fromJson(e)).toList();
  }

  static Future<void> enroll(int classId, String token) async {
    await _post('enroll', {'class_id': classId}, token: token);
  }

  static Future<ClassDetail> classDetail(int id, String token) async {
    final d = await _get('class', token: token, params: '&id=$id');
    return ClassDetail.fromJson(d);
  }

  static Future<List<Attendance>> attendance(String token) async {
    final d = await _get('attendance', token: token);
    return (d['attendance'] as List).map((e) => Attendance.fromJson(e)).toList();
  }

  static Future<void> mark(int classId, int userId, String status, String token) async {
    await _post('mark', {'class_id': classId, 'user_id': userId, 'status': status}, token: token);
  }

  static Future<Quiz> quiz(int id, String token) async {
    final d = await _get('quiz', token: token, params: '&id=$id');
    return Quiz.fromJson(d);
  }

  static Future<Map<String, dynamic>> submitQuiz(int quizId, Map<int, String> answers, String token) async {
    final ans = answers.map((k, v) => MapEntry(k.toString(), v));
    return await _post('submit_quiz', {'quiz_id': quizId, 'answers': ans}, token: token);
  }

  static Future<void> createClass(String token, String title, String desc, String type) async {
    await _post('create_class', {'title': title, 'description': desc, 'type': type}, token: token);
  }

  static Future<Map<String, dynamic>> classStudents(String token, int classId) async {
    return await _get('class_students', token: token, params: '&id=$classId');
  }

  static Future<Map<String, dynamic>> users(String token) async {
    return await _get('users', token: token);
  }

  static Future<void> createTeacher(String token, String name, String email, String password) async {
    await _post('create_teacher', {'name': name, 'email': email, 'password': password}, token: token);
  }
}
