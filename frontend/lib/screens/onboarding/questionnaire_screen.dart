import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

class QuestionnaireScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const QuestionnaireScreen({super.key, required this.onComplete});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  List<dynamic> _questions = [];
  int _current = 0;
  final Map<String, dynamic> _answers = {};
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final data = await ApiService.getQuestions();
      setState(() { _questions = data['questions']; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _answer(dynamic value) {
    final q = _questions[_current];
    setState(() => _answers[q['key']] = value);
  }

  void _next() {
    if (_answers[_questions[_current]['key']] == null) return;
    if (_current < _questions.length - 1) {
      setState(() => _current++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_current > 0) setState(() => _current--);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final responses = <String, dynamic>{};
      for (final entry in _answers.entries) {
        final v = entry.value;
        responses[entry.key] = v is List ? v.join(', ') : v.toString();
      }
      await ApiService.submitQuestionnaire(responses);
      widget.onComplete();
    } catch (e) {
      setState(() { _error = e.toString(); _submitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_questions.isEmpty) {
      return Scaffold(body: Center(child: Text(_error ?? 'No questions found')));
    }

    final q = _questions[_current];
    final progress = (_current + 1) / _questions.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Progress bar
              Row(children: [
                if (_current > 0)
                  GestureDetector(
                    onTap: _back,
                    child: Icon(Icons.arrow_back_ios_rounded, size: 20, color: MindfulColors.ink2),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: MindfulColors.bg2,
                      valueColor: AlwaysStoppedAnimation(MindfulColors.accent),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${_current + 1}/${_questions.length}',
                    style: TextStyle(fontSize: 12, color: MindfulColors.ink3, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 40),
              Text(q['text'] as String, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),
              Expanded(child: _buildInput(q)),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: ElevatedButton(
                  onPressed: (_answers[q['key']] == null || _submitting) ? null : _next,
                  child: _submitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(_current == _questions.length - 1 ? 'Finish' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(Map<String, dynamic> q) {
    if (q['type'] == 'scale') {
      final labels = List<String>.from(q['labels']);
      final current = (_answers[q['key']] as int?) ?? 0;
      return Column(
        children: List.generate(labels.length, (i) {
          final val = i + 1;
          final selected = current == val;
          return GestureDetector(
            onTap: () => _answer(val),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: selected ? MindfulColors.accent : MindfulColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? MindfulColors.accent : MindfulColors.bg2,
                  width: selected ? 0 : 1,
                ),
              ),
              child: Row(
                children: [
                  Text('$val', style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : MindfulColors.ink3,
                    fontSize: 14,
                  )),
                  const SizedBox(width: 14),
                  Text(labels[i], style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white : MindfulColors.ink,
                    fontSize: 15,
                  )),
                  const Spacer(),
                  if (selected) const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          );
        }),
      );
    }

    // multi-select
    final options = List<String>.from(q['options']);
    final selected = (_answers[q['key']] as List<String>?) ?? [];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((opt) {
        final isOn = selected.contains(opt);
        return GestureDetector(
          onTap: () {
            final next = List<String>.from(selected);
            isOn ? next.remove(opt) : next.add(opt);
            _answer(next.isEmpty ? null : next);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isOn ? MindfulColors.accent : MindfulColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: isOn ? MindfulColors.accent : MindfulColors.bg2),
            ),
            child: Text(opt, style: TextStyle(
              color: isOn ? Colors.white : MindfulColors.ink,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            )),
          ),
        );
      }).toList(),
    );
  }
}
