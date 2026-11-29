import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edu_platform_app/main.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/screens/teacher_home.dart';

void main() {
  testWidgets('login times out and allows another attempt', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final pending = Completer<http.Response>();
    await http.runWithClient(() async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'x@example.test');
      await tester.enterText(find.byType(TextField).at(1), 'password');
      await tester.tap(find.text('Login'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));
      await tester.pump();
      expect(find.textContaining('সার্ভারের উত্তর পেতে দেরি হচ্ছে'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      pending.complete(http.Response('{}', 200));
      await tester.pump();
    }, () => MockClient((request) => pending.future));
  });

  testWidgets('failed class creation shows an error', (tester) async {
    SharedPreferences.setMockInitialValues({'api_token': 'valid'});
    await http.runWithClient(() async {
      await tester.pumpWidget(MaterialApp(home: TeacherHome(
        user: User(id: 1, name: 'Teacher', email: 'x', role: 'teacher'),
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Title required'), findsOneWidget);
    }, () => MockClient((request) async {
      if (request.url.queryParameters['action'] == 'classes') {
        return http.Response(jsonEncode({'classes': []}), 200);
      }
      return http.Response(jsonEncode({'error': 'Title required'}), 422);
    }));
  });
}
