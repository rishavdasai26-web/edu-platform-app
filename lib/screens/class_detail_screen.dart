import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';
import 'package:edu_platform_app/screens/quiz_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final int classId;
  const ClassDetailScreen({super.key, required this.classId});
  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  ClassDetail? _d;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await Storage.getToken();
    _d = await ApiService.classDetail(widget.classId, t!);
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _enroll() async {
    final t = await Storage.getToken();
    await ApiService.enroll(widget.classId, t!);
    _load();
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _d == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final c = _d!.cls;
    return Scaffold(
      appBar: AppBar(title: Text(c.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(c.description),
          const SizedBox(height: 12),
          if (c.type == 'live' && c.meetLink != null)
            ElevatedButton(
                onPressed: () => _open(c.meetLink!), child: const Text('Join Live Class')),
          if (c.type == 'recorded' && c.videoUrl != null)
            ElevatedButton(
                onPressed: () => _open(c.videoUrl!), child: const Text('Watch Recorded Video')),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _enroll, child: const Text('Enroll & Mark Attendance')),
          const SizedBox(height: 16),
          const Text('Materials', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._d!.materials.map((m) => ListTile(
                title: Text(m.title),
                subtitle: Text(m.fileUrl ?? ''),
                onTap: m.fileUrl != null ? () => _open(m.fileUrl!) : null,
              )),
          if (_d!.quiz != null)
            ElevatedButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => QuizScreen(quizId: _d!.quiz!.id))),
                child: Text('Take Quiz: ${_d!.quiz!.title}')),
        ],
      ),
    );
  }
}
