import 'package:edu_platform_app/screens/load_error.dart';
import 'package:flutter/material.dart';
import 'package:edu_platform_app/models.dart';
import 'package:edu_platform_app/services/api_service.dart';
import 'package:edu_platform_app/services/storage.dart';

class QuizScreen extends StatefulWidget {
  final int quizId;
  const QuizScreen({super.key, required this.quizId});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Quiz? _quiz;
  final Map<int, String> _answers = {};
  bool _loading = true;
  String? _loadError;
  bool _done = false;
  int _score = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() { _loading = true; _loadError = null; });
    try {
      final t = await Storage.getToken();
      final quiz = await ApiService.quiz(widget.quizId, t!);
      if (!mounted) return;
      setState(() => _quiz = quiz);
    } catch (e) {
      if (mounted) setState(() => _loadError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    try {
      final t = await Storage.getToken();
      final r = await ApiService.submitQuiz(widget.quizId, _answers, t!);
      if (!mounted) return;
      setState(() {
        _done = true;
        _score = r['score'] ?? 0;
        _total = r['total'] ?? 0;
      });
    } catch (e) {
      if (mounted) showActionError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading && _loadError != null) {
      return Scaffold(appBar: AppBar(), body: LoadError(message: _loadError!, onRetry: _load));
    }
    if (_loading || _quiz == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(_quiz!.title)),
      body: _done
          ? Center(
              child: Text('Score: $_score / $_total',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._quiz!.questions.asMap().entries.map((e) {
                  final q = e.value;
                  final i = e.key;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Q${i + 1}. ${q.question}'),
                          RadioListTile(
                              value: 'A',
                              groupValue: _answers[q.id],
                              title: Text(q.a),
                              onChanged: (v) => setState(() => _answers[q.id] = v!)),
                          RadioListTile(
                              value: 'B',
                              groupValue: _answers[q.id],
                              title: Text(q.b),
                              onChanged: (v) => setState(() => _answers[q.id] = v!)),
                          RadioListTile(
                              value: 'C',
                              groupValue: _answers[q.id],
                              title: Text(q.c),
                              onChanged: (v) => setState(() => _answers[q.id] = v!)),
                          RadioListTile(
                              value: 'D',
                              groupValue: _answers[q.id],
                              title: Text(q.d),
                              onChanged: (v) => setState(() => _answers[q.id] = v!)),
                        ],
                      ),
                    ),
                  );
                }),
                ElevatedButton(onPressed: _submit, child: const Text('Submit Quiz')),
              ],
            ),
    );
  }
}
