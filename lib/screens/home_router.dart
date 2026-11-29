import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';
import 'package:edu_platform_app/screens/login_screen.dart';
import 'package:edu_platform_app/screens/student_home.dart';
import 'package:edu_platform_app/screens/teacher_home.dart';
import 'package:edu_platform_app/screens/admin_home.dart';
import 'package:edu_platform_app/screens/load_error.dart';

class HomeRouter extends StatefulWidget {
  const HomeRouter({super.key});
  @override
  State<HomeRouter> createState() => _HomeRouterState();
}

class _HomeRouterState extends State<HomeRouter> {
  User? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    try {
      final token = await Storage.getToken();
      if (token == null || token.isEmpty) {
        _goLogin();
        return;
      }
      final u = await ApiService.me(token);
      if (!mounted) return;
      setState(() { _user = u; _loading = false; });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await Storage.clear();
        _goLogin();
      } else if (mounted) {
        setState(() { _error = errorMessage(e); _loading = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _error = errorMessage(e); _loading = false; });
    }
  }

  void _goLogin() {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) return Scaffold(body: LoadError(message: _error!, onRetry: _init));
    if (_user == null) return Scaffold(body: LoadError(message: 'তথ্য পাওয়া যায়নি।', onRetry: _init));
    if (_user!.role == 'teacher') return TeacherHome(user: _user!);
    if (_user!.role == 'admin') return AdminHome(user: _user!);
    return StudentHome(user: _user!);
  }
}
