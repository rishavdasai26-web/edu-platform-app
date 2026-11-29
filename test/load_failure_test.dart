import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edu_platform_app/main.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/screens/student_home.dart';
import 'package:edu_platform_app/screens/teacher_home.dart';
import 'package:edu_platform_app/screens/admin_home.dart';
import 'package:edu_platform_app/screens/class_detail_screen.dart';
import 'package:edu_platform_app/screens/quiz_screen.dart';
import 'package:edu_platform_app/screens/mark_attendance_screen.dart';

http.Response jsonResponse(Map<String, dynamic> body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  final user = User(id: 1, name: 'Test', email: 'x@example.test', role: 'student');
  final cases = <(String, Widget, String)>[
    ('student', StudentHome(user: user), 'My Classes'),
    ('teacher', TeacherHome(user: user), 'Create Class'),
    ('admin', AdminHome(user: user), 'All Users'),
    ('class detail', const ClassDetailScreen(classId: 1), 'Test class'),
    ('quiz', const QuizScreen(quizId: 1), 'Test quiz'),
    ('attendance', const MarkAttendanceScreen(classId: 1), 'No students enrolled in this class yet.'),
  ];

  for (final c in cases) {
    testWidgets('${c.$1}: network failure is visible and retry recovers', (tester) async {
      SharedPreferences.setMockInitialValues({'api_token': 'test'});
      var offline = true;
      await http.runWithClient(() async {
        await tester.pumpWidget(MaterialApp(home: c.$2));
        await tester.pumpAndSettle();
        expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        offline = false;
        await tester.tap(find.text('আবার চেষ্টা করুন'));
        await tester.pumpAndSettle();
        expect(find.text(c.$3), findsOneWidget);
        expect(find.text('আবার চেষ্টা করুন'), findsNothing);
      }, () => MockClient((request) async {
        if (offline) throw http.ClientException('offline');
        switch (request.url.queryParameters['action']) {
          case 'classes': return jsonResponse({'classes': []});
          case 'attendance': return jsonResponse({'attendance': []});
          case 'users': return jsonResponse({'users': []});
          case 'class': return jsonResponse({'class': {'id': 1, 'title': 'Test class'}, 'materials': [], 'quiz': null});
          case 'quiz': return jsonResponse({'quiz': {'id': 1, 'title': 'Test quiz'}, 'questions': []});
          case 'class_students': return jsonResponse({'students': []});
          default: return jsonResponse({'error': 'unexpected'}, 400);
        }
      }));
    });
  }

  testWidgets('saved session survives temporary network failure and retries', (tester) async {
    SharedPreferences.setMockInitialValues({'api_token': 'valid'});
    var offline = true;
    await http.runWithClient(() async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('api_token'), 'valid');
      offline = false;
      await tester.tap(find.text('আবার চেষ্টা করুন'));
      await tester.pumpAndSettle();
      expect(find.text('Hi, Test'), findsOneWidget);
    }, () => MockClient((request) async {
      if (offline) throw http.ClientException('offline');
      switch (request.url.queryParameters['action']) {
        case 'me': return jsonResponse({'user': {'id': 1, 'name': 'Test', 'email': 'x', 'role': 'student'}});
        case 'classes': return jsonResponse({'classes': []});
        case 'attendance': return jsonResponse({'attendance': []});
        default: return jsonResponse({'error': 'unexpected'}, 400);
      }
    }));
  });

  testWidgets('invalid session returns to login', (tester) async {
    SharedPreferences.setMockInitialValues({'api_token': 'invalid'});
    await http.runWithClient(() async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('api_token'), isNull);
    }, () => MockClient((request) async => jsonResponse({'error': 'Unauthorized'}, 401)));
  });
}
