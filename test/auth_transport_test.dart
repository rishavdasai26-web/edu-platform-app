import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edu_platform_app/main.dart';
import 'package:edu_platform_app/services/api_service.dart';

http.Response respond(Map<String, dynamic> body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  testWidgets('login reaches student dashboard when host drops Authorization', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final actions = <String>[];
    await http.runWithClient(() async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'test@example.test');
      await tester.enterText(find.byType(TextField).at(1), 'test-password');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Hi, Test'), findsOneWidget);
      expect(find.text('My Classes'), findsOneWidget);
      expect(actions, containsAll(['login', 'me', 'classes', 'attendance']));
    }, () => MockClient((request) async {
      final action = request.url.queryParameters['action']!;
      actions.add(action);
      if (action == 'login') {
        expect(request.headers['x-api-token'], isNull);
        return respond({'user': {'id': 1, 'name': 'Test', 'email': 'test@example.test',
          'role': 'student', 'api_token': 'example-token'}});
      }
      // Simulates the observed host behavior: ignore the Authorization header.
      if (request.headers['x-api-token'] != 'example-token') {
        return respond({'error': 'Unauthorized'}, 401);
      }
      switch (action) {
        case 'me': return respond({'user': {'id': 1, 'name': 'Test', 'email': 'test@example.test', 'role': 'student'}});
        case 'classes': return respond({'classes': []});
        case 'attendance': return respond({'attendance': []});
        default: return respond({'error': 'Unexpected action'}, 400);
      }
    }));
  });

  test('both GET and POST send alternate token in headers, not query', () async {
    final seen = <String>[];
    await http.runWithClient(() async {
      await ApiService.me('test-token');
      await ApiService.enroll(1, 'test-token');
    }, () => MockClient((request) async {
      expect(request.headers['x-api-token'], 'test-token');
      expect(request.headers['authorization'], 'Bearer test-token');
      expect(request.url.queryParameters.containsKey('token'), isFalse);
      final action = request.url.queryParameters['action']!;
      seen.add(action);
      if (action == 'me') return respond({'user': {'id': 1, 'name': 'X', 'email': 'x'}});
      return respond({'success': true});
    }));
    expect(seen, ['me', 'enroll']);
  });
}
