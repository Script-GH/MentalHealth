import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

const _tags = ['School', 'Sleep', 'Friends', 'Family', 'Health', 'Money', 'Exercise', 'Alone time', 'Work'];

const _moodReplies = {
  1: "That sounds heavy. Thank you for showing up anyway.",
  2: "A low day. Naming it is a real step.",
  3: "Okay is okay. Let's capture it.",
  4: "Glad today has some lightness in it.",
  5: "Love that. Let's remember what made it good.",
};

const _writingPrompts = [
  "What took up the most space in your head today?",
  "What's one thing that felt hard today — and one that felt okay?",
  "If today had a colour, what would it be, and why?",
  "What do you wish someone knew about how you're feeling?",
  "What would make tomorrow feel a little lighter?",
];

class CheckInSheet extends StatefulWidget {
  const CheckInSheet({super.key});

  @override
  State<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<CheckInSheet> {
  int _step = 0;
  int _mood = 3;
  double _intensity = 5;
  double _energy = 5;
  double _stress = 3;
  final Set<String> _selectedTags = {};
  final _notesCtrl = TextEditingController();
  bool _submitting = false;
  String? _reflection;
  late final String _writingPrompt;

  @override
  void initState() {
    super.initState();
    final seed = DateTime.now().day % _writingPrompts.length;
    _writingPrompt = _writingPrompts[seed];
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final result = await ApiService.submitCheckIn(
        mood: _mood,
        energy: _energy.round(),
        stress: _stress.round(),
        tags: _selectedTags.toList(),
        notes: _notesCtrl.text,
      );
      setState(() { _reflection = result['ai_reflection']; _step = 3; });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: MindfulColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: _step == 3 ? _buildDone(ctrl) : _buildSteps(ctrl),
      ),
    );
  }

  Widget _buildSteps(ScrollController ctrl) {
    return ListView(
      controller: ctrl,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        _handle(),
        const SizedBox(height: 20),
        // Step progress bar
        Row(children: List.generate(3, (i) => Expanded(child: Container(
          height: 4, margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
          decoration: BoxDecoration(
            color: i <= _step ? MindfulColors.accent : MindfulColors.bg2,
            borderRadius: BorderRadius.circular(99),
          ),
        )))),
        const SizedBox(height: 28),
        if (_step == 0) ..._moodStep(),
        if (_step == 1) ..._contextStep(),
        if (_step == 2) ..._journalStep(),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _submitting ? null : () {
            if (_step < 2) setState(() => _step++);
            else _submit();
          },
          child: _submitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_step == 2 ? 'Save check-in' : 'Continue'),
                  if (_step < 2) ...[const SizedBox(width: 6), const Icon(Icons.arrow_forward_rounded, size: 17)],
                ]),
        ),
        if (_step > 0) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() => _step--),
            style: TextButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
            child: const Text('Back'),
          ),
        ],
      ],
    );
  }

  // ── Step 0: Mood ─────────────────────────────────────────────

  List<Widget> _moodStep() => [
    Text(_formatCheckInDate(DateTime.now()), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
        color: MindfulColors.ink3, letterSpacing: 0.5)),
    const SizedBox(height: 6),
    Text('How are you feeling\nright now?', style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 24),
    // Mood orbs
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(5, (i) {
      final val = i + 1;
      final sel = _mood == val;
      return GestureDetector(
        onTap: () => setState(() => _mood = val),
        child: Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: sel ? 52 : 44, height: sel ? 52 : 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: MindfulColors.moodColor(val),
              boxShadow: sel ? [BoxShadow(
                color: MindfulColors.moodColor(val).withOpacity(0.40),
                blurRadius: 14, offset: const Offset(0, 5),
              )] : [],
            ),
          ),
          const SizedBox(height: 7),
          Text(MindfulColors.moodLabel(val), style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: sel ? MindfulColors.ink : MindfulColors.ink3,
          )),
        ]),
      );
    })),
    const SizedBox(height: 20),
    // Empathetic reply
    AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Container(
        key: ValueKey(_mood),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MindfulColors.surface2, borderRadius: BorderRadius.circular(18)),
        child: Text(
          '"${_moodReplies[_mood]}"',
          style: GoogleFonts.newsreader(fontSize: 17, fontStyle: FontStyle.italic,
              color: MindfulColors.ink, height: 1.4),
        ),
      ),
    ),
    const SizedBox(height: 18),
    // Intensity slider
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('How strong is it?', style: TextStyle(fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          const Spacer(),
          Text('${_intensity.round()}/10', style: TextStyle(fontWeight: FontWeight.w700,
              color: MindfulColors.moodColor(_mood), fontSize: 15)),
        ]),
        Slider(
          value: _intensity, min: 1, max: 10, divisions: 9,
          activeColor: MindfulColors.moodColor(_mood),
          inactiveColor: MindfulColors.bg2,
          onChanged: (v) => setState(() => _intensity = v),
        ),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('barely there', style: TextStyle(fontSize: 11, color: MindfulColors.ink3)),
          Text('all-consuming', style: TextStyle(fontSize: 11, color: MindfulColors.ink3)),
        ]),
      ]),
    ),
  ];

  // ── Step 1: Context / tags + energy/stress ───────────────────

  List<Widget> _contextStep() => [
    const Text('Step 2 of 3', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
        color: MindfulColors.ink3, letterSpacing: 0.5)),
    const SizedBox(height: 6),
    Text("What's shaping today?", style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 6),
    const Text('Tap anything that\'s playing a part.', style: TextStyle(color: MindfulColors.ink3, fontSize: 14)),
    const SizedBox(height: 18),
    Wrap(spacing: 8, runSpacing: 8, children: _tags.map((t) {
      final on = _selectedTags.contains(t);
      return GestureDetector(
        onTap: () => setState(() => on ? _selectedTags.remove(t) : _selectedTags.add(t)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: on ? MindfulColors.accent : MindfulColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: on ? MindfulColors.accent : MindfulColors.bg2),
          ),
          child: Text(t, style: TextStyle(
            color: on ? Colors.white : MindfulColors.ink,
            fontWeight: FontWeight.w500, fontSize: 14,
          )),
        ),
      );
    }).toList()),
    const SizedBox(height: 22),
    _sliderRow('Energy', _energy, 1, 10, (v) => setState(() => _energy = v), MindfulColors.accent),
    const SizedBox(height: 16),
    _sliderRow('Stress', _stress, 1, 5, (v) => setState(() => _stress = v), MindfulColors.m2),
  ];

  Widget _sliderRow(String label, double value, double min, double max, ValueChanged<double> onChange, Color color) =>
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          const Spacer(),
          Text(value.round().toString(), style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 16)),
        ]),
        Slider(value: value, min: min, max: max, divisions: (max - min).round(),
            activeColor: color, inactiveColor: MindfulColors.bg2, onChanged: onChange),
      ]),
    );

  // ── Step 2: Journal / notes ──────────────────────────────────

  List<Widget> _journalStep() => [
    const Text('Step 3 of 3 · optional', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
        color: MindfulColors.ink3, letterSpacing: 0.5)),
    const SizedBox(height: 6),
    Text('Want to write it out?', style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 18),
    // AI writing prompt
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.accent50, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome_rounded, size: 15, color: MindfulColors.accentDeep),
          const SizedBox(width: 6),
          const Text('a prompt, if it helps', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
              color: MindfulColors.accentDeep, letterSpacing: 0.4)),
        ]),
        const SizedBox(height: 8),
        Text('"$_writingPrompt"', style: GoogleFonts.newsreader(
          fontSize: 17, fontStyle: FontStyle.italic, color: MindfulColors.accentDeep, height: 1.4,
        )),
      ]),
    ),
    const SizedBox(height: 14),
    TextField(
      controller: _notesCtrl,
      maxLines: 6,
      style: GoogleFonts.newsreader(fontSize: 17, color: MindfulColors.ink, height: 1.55),
      decoration: const InputDecoration(
        hintText: 'Start writing, or skip — both are fine.',
        alignLabelWithHint: true,
      ),
    ),
  ];

  // ── Done screen ──────────────────────────────────────────────

  Widget _buildDone(ScrollController ctrl) => ListView(
    controller: ctrl,
    padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
    children: [
      _handle(),
      const SizedBox(height: 32),
      Center(child: Container(
        width: 80, height: 80,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: MindfulColors.accent),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
      )),
      const SizedBox(height: 16),
      const Center(child: Text('Checked in.', style: TextStyle(fontSize: 28,
          fontWeight: FontWeight.w600, color: MindfulColors.ink))),
      const SizedBox(height: 20),
      if (_reflection != null)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.auto_awesome_rounded, size: 16, color: MindfulColors.accentDeep),
              const SizedBox(width: 6),
              const Text('a small thought', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                  color: MindfulColors.accentDeep, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 8),
            Text('"$_reflection"', style: GoogleFonts.newsreader(
                fontSize: 17, fontStyle: FontStyle.italic, color: MindfulColors.ink, height: 1.4)),
          ]),
        ),
      const SizedBox(height: 24),
      ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Done')),
    ],
  );

  Widget _handle() => Center(child: Container(
    width: 36, height: 4,
    decoration: BoxDecoration(color: MindfulColors.bg2, borderRadius: BorderRadius.circular(99)),
  ));
}

String _formatCheckInDate(DateTime dt) {
  final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final h = dt.hour, m = dt.minute;
  final hStr = h % 12 == 0 ? '12' : '${h % 12}';
  final mStr = m.toString().padLeft(2, '0');
  final ampm = h < 12 ? 'AM' : 'PM';
  return '${days[dt.weekday - 1]} · $hStr:$mStr $ampm';
}
