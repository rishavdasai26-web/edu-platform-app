import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:pointycastle/export.dart';
import 'package:edu_platform_app/models.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiService {
  // ⚠️ আপনার domain অনুযায়ী বদলান (https না চললে http ব্যবহার করুন)
  static const String base = 'https://rishavdasai26.liveblog365.com/edu-platform/api.php';

  // ফ্রি হোস্টিং (ezyro/ProFreeHost) ব্রাউজার ছাড়া ক্লায়েন্ট কেটে দেয়,
  // তাই ব্রাউজারের মতো User-Agent পাঠানো বাধ্যতামূলক।
  static const String _ua =
      'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36';

  // হোস্টের aes.js সিকিউরিটি চেক পাস করার পর পাওয়া __test কুকি এখানে জমা থাকে।
  static String? _testCookie;

  static Map<String, String> _headers(String? token) {
    final h = <String, String>{
      'Content-Type': 'application/json',
      'User-Agent': _ua,
    };
    if (token != null && token.isNotEmpty) {
      h['Authorization'] = 'Bearer $token';
      // This host strips Authorization, but passes X-API-Token to PHP.
      h['X-API-Token'] = token;
    }
    if (_testCookie != null) h['Cookie'] = _testCookie!;
    return h;
  }

  // হোস্টের সিকিউরিটি চ্যালেঞ্জ পেজ কি না — aes.js + toNumbers থাকলেই বোঝা যায়।
  static bool _isChallenge(String body) =>
      body.contains('slowAES') && body.contains('toNumbers("');

  // চ্যালেঞ্জ পেজের a,b,c থেকে __test কুকির মান হিসাব করা হয়
  // (AES-128-CBC decrypt → hex) — ঠিক যেভাবে ব্রাউজারের JS করে।
  static String _solveChallenge(String body) {
    final parts = RegExp(r'toNumbers\("([0-9a-f]{32})"\)')
        .allMatches(body)
        .map((m) => m.group(1)!)
        .toList();
    if (parts.length < 3) {
      throw Exception('সিকিউরিটি চেক পড়া গেল না — একটু পরে আবার চেষ্টা করুন');
    }

    Uint8List hexBytes(String s) => Uint8List.fromList(List.generate(
        s.length ~/ 2, (i) => int.parse(s.substring(i * 2, i * 2 + 2), radix: 16)));

    final key = hexBytes(parts[0]);
    final iv = hexBytes(parts[1]);
    final cipher = hexBytes(parts[2]);

    final cbc = CBCBlockCipher(AESEngine())
      ..init(false, ParametersWithIV(KeyParameter(key), iv));

    final out = Uint8List(cipher.length);
    var offset = 0;
    while (offset < cipher.length) {
      offset += cbc.processBlock(cipher, offset, out, offset);
    }

    final value = out.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    _testCookie = '__test=$value';
    return _testCookie!;
  }

  // টেস্টের জন্য অভ্যন্তরীণ চ্যালেঞ্জ-সমাধান ফাংশন খোলা
  static bool testIsChallenge(String body) => _isChallenge(body);
  static String testSolveChallenge(String body) => _solveChallenge(body);

  // প্রতিটা রিকোয়েস্ট পাঠানোর সাধারণ পথ: চ্যালেঞ্জ এলে সমাধান করে একবার আবার চেষ্টা করে।
  static Future<http.Response> _run(
      Future<http.Response> Function(Map<String, String> headers) req,
      String? token) async {
    try {
      var res = await req(_headers(token)).timeout(const Duration(seconds: 15));
      if (_isChallenge(res.body)) {
        _solveChallenge(res.body);
        res = await req(_headers(token)).timeout(const Duration(seconds: 15));
      }
      return res;
    } on TimeoutException {
      throw const ApiException('সার্ভারের উত্তর পেতে দেরি হচ্ছে। সংযোগ দেখে আবার চেষ্টা করুন।');
    } on http.ClientException {
      throw const ApiException('সার্ভারে সংযোগ করা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।');
    }
  }

  static dynamic _handle(http.Response res) {
    if (_isChallenge(res.body)) {
      throw Exception('হোস্টিং সিকিউরিটি চেক পাস হয়নি — একটু পরে আবার চেষ্টা করুন');
    }
    dynamic data;
    try {
      data = jsonDecode(res.body);
    } on FormatException {
      throw ApiException('সার্ভার থেকে সঠিক উত্তর পাওয়া যায়নি। আবার চেষ্টা করুন।', statusCode: res.statusCode);
    }
    if (res.statusCode >= 400) {
      final msg = (data is Map && data['error'] != null)
          ? data['error'].toString()
          : 'সার্ভারে সমস্যা হয়েছে (${res.statusCode})';
      throw ApiException(msg, statusCode: res.statusCode);
    }
    return data;
  }

  static Future<Map<String, dynamic>> _post(
      String action, Map<String, dynamic> body,
      {String? token}) async {
    final res = await _run(
        (h) => http.post(Uri.parse('$base?action=$action'),
            headers: h, body: jsonEncode(body)),
        token);
    return _handle(res);
  }

  static Future<Map<String, dynamic>> _get(String action,
      {String? token, String params = ''}) async {
    final res = await _run(
        (h) => http.get(Uri.parse('$base?action=$action$params'), headers: h),
        token);
    return _handle(res);
  }

  static Future<User> login(String email, String password) async {
    final d = await _post('login', {'email': email, 'password': password});
    return User.fromJson(d['user']);
  }

  static Future<User> register(
      String name, String email, String password, String role) async {
    final d = await _post('register',
        {'name': name, 'email': email, 'password': password, 'role': role});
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
    return (d['attendance'] as List)
        .map((e) => Attendance.fromJson(e))
        .toList();
  }

  static Future<void> mark(
      int classId, int userId, String status, String token) async {
    await _post('mark',
        {'class_id': classId, 'user_id': userId, 'status': status},
        token: token);
  }

  static Future<Quiz> quiz(int id, String token) async {
    final d = await _get('quiz', token: token, params: '&id=$id');
    return Quiz.fromJson(d);
  }

  static Future<Map<String, dynamic>> submitQuiz(
      int quizId, Map<int, String> answers, String token) async {
    final ans = answers.map((k, v) => MapEntry(k.toString(), v));
    return await _post('submit_quiz', {'quiz_id': quizId, 'answers': ans},
        token: token);
  }

  static Future<void> createClass(
      String token, String title, String desc, String type) async {
    await _post('create_class',
        {'title': title, 'description': desc, 'type': type},
        token: token);
  }

  static Future<Map<String, dynamic>> classStudents(
      String token, int classId) async {
    return await _get('class_students', token: token, params: '&id=$classId');
  }

  static Future<Map<String, dynamic>> users(String token) async {
    return await _get('users', token: token);
  }

  static Future<void> createTeacher(
      String token, String name, String email, String password) async {
    await _post('create_teacher',
        {'name': name, 'email': email, 'password': password},
        token: token);
  }
}
