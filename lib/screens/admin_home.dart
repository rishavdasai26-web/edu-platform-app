import 'package:edu_platform_app/screens/load_error.dart';
import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';
import 'package:edu_platform_app/screens/login_screen.dart';

class AdminHome extends StatefulWidget {
  final User user;
  const AdminHome({super.key, required this.user});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  List<dynamic> _users = [];
  bool _loading = true;
  String? _loadError;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() { _loading = true; _loadError = null; });
    try {
      final t = await Storage.getToken();
      final d = await ApiService.users(t!);
      if (!mounted) return;
      setState(() => _users = d['users']);
    } catch (e) {
      if (mounted) setState(() => _loadError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createTeacher() async {
    try {
      final t = await Storage.getToken();
      await ApiService.createTeacher(t!, _name.text, _email.text, _pass.text);
      _name.clear();
      _email.clear();
      _pass.clear();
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
        title: Text('Admin: ${widget.user.name}'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? LoadError(message: _loadError!, onRetry: _load)
              : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Create Teacher', style: TextStyle(fontWeight: FontWeight.bold)),
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
                TextField(
                    controller: _pass,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true),
                ElevatedButton(onPressed: _createTeacher, child: const Text('Create Teacher')),
                const SizedBox(height: 16),
                const Text('All Users', style: TextStyle(fontWeight: FontWeight.bold)),
                ..._users.map((u) => ListTile(
                      title: Text(u['name']),
                      subtitle: Text('${u['email']} • ${u['role']}'),
                    )),
              ],
            ),
    );
  }
}
