import 'package:edu_platform_app/screens/load_error.dart';
import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';
import 'package:edu_platform_app/screens/login_screen.dart';
import 'package:edu_platform_app/screens/mark_attendance_screen.dart';

class TeacherHome extends StatefulWidget {
  final User user;
  const TeacherHome({super.key, required this.user});
  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  List<ClassItem> _classes = [];
  bool _loading = true;
  String? _loadError;
  final _title = TextEditingController();
  final _desc = TextEditingController();
  String _type = 'live';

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
      if (!mounted) return;
      setState(() => _classes = classes);
    } catch (e) {
      if (mounted) setState(() => _loadError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    try {
      final t = await Storage.getToken();
      await ApiService.createClass(t!, _title.text, _desc.text, _type);
      _title.clear();
      _desc.clear();
      _load();
    } catch (e) {
      if (mounted) showActionError(context, e);
    }
  }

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
        title: Text('Teacher: ${widget.user.name}'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? LoadError(message: _loadError!, onRetry: _load)
              : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Create Class', style: TextStyle(fontWeight: FontWeight.bold)),
                TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
                TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Description')),
                DropdownButton<String>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: 'live', child: Text('Live')),
                    DropdownMenuItem(value: 'recorded', child: Text('Recorded')),
                  ],
                  onChanged: (v) => setState(() => _type = v!),
                ),
                ElevatedButton(onPressed: _create, child: const Text('Create')),
                const SizedBox(height: 16),
                const Text('My Classes', style: TextStyle(fontWeight: FontWeight.bold)),
                ..._classes.map((c) => ListTile(
                      title: Text(c.title),
                      subtitle: Text(c.type),
                      onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => MarkAttendanceScreen(classId: c.id)))
                          .then((_) => _load()),
                    )),
              ],
            ),
    );
  }
}
