import 'package:edu_platform_app/screens/load_error.dart';
import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final int classId;
  const MarkAttendanceScreen({super.key, required this.classId});
  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  List<StudentRow> _students = [];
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
      final d = await ApiService.classStudents(t!, widget.classId);
      final students = (d['students'] as List).map((e) => StudentRow.fromJson(e)).toList();
      if (!mounted) return;
      setState(() => _students = students);
    } catch (e) {
      if (mounted) setState(() => _loadError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    try {
      final t = await Storage.getToken();
      for (final s in _students) {
        final st = s.status ?? 'present';
        await ApiService.mark(widget.classId, s.id, st, t!);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Attendance saved')));
    } catch (e) {
      if (mounted) showActionError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? LoadError(message: _loadError!, onRetry: _load)
              : ListView(
              children: [
                ..._students.map((s) => ListTile(
                      title: Text(s.name),
                      subtitle: Text(s.email),
                      trailing: ToggleButtons(
                        isSelected: [s.status != 'absent', s.status == 'absent'],
                        onPressed: (i) =>
                            setState(() => s.status = i == 0 ? 'present' : 'absent'),
                        children: const [Text('Present'), Text('Absent')],
                      ),
                    )),
                if (_students.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No students enrolled in this class yet.')),
              ],
            ),
      floatingActionButton:
          FloatingActionButton(onPressed: _loading || _loadError != null ? null : _save, child: const Icon(Icons.save)),
    );
  }
}
