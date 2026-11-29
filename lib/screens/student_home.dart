import 'package:edu_platform_app/screens/load_error.dart';
import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';
import 'package:edu_platform_app/screens/class_detail_screen.dart';
import 'package:edu_platform_app/screens/login_screen.dart';

class StudentHome extends StatefulWidget {
  final User user;
  const StudentHome({super.key, required this.user});
  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  List<ClassItem> _classes = [];
  List<Attendance> _att = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() { _loading = true; _loadError = null; });
    try {
      final t = await Storage.getToken();
      final classes = await ApiService.classes(t!);
      final attendance = await ApiService.attendance(t);
      if (!mounted) return;
      setState(() { _classes = classes; _att = attendance; });
    } catch (e) {
      if (mounted) setState(() => _loadError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _count(String s) => _att.where((e) => e.status == s).length;

  Future<void> _logout() async {
    await Storage.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${widget.user.name}'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? LoadError(message: _loadError!, onRetry: _load)
              : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                        'Attendance — Present: ${_count('present')}   Absent: ${_count('absent')}'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('My Classes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ..._classes.map((c) => ListTile(
                      title: Text(c.title),
                      subtitle: Text(c.type),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ClassDetailScreen(classId: c.id)))
                          .then((_) => _load()),
                    )),
                if (_classes.isEmpty) const Text('No classes enrolled yet.'),
              ],
            ),
    );
  }
}
