import 'package:flutter/material.dart';
import 'package:edu_platform_app/screens/login_screen.dart';
import 'package:edu_platform_app/screens/home_router.dart';
import 'package:edu_platform_app/services/storage.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduPlatform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: Storage.getToken(),
      builder: (ctx, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.data != null && snap.data!.isNotEmpty) {
          return const HomeRouter();
        }
        return const LoginScreen();
      },
    );
  }
}
