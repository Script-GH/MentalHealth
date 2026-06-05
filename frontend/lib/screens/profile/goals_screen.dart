import 'package:flutter/material.dart';
import '../../theme.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final List<_Habit> _habits = [
    _Habit(name: 'Sleep before midnight',  progress: '5/7', done: true),
    _Habit(name: 'Move my body',           progress: '4/7', done: true),
    _Habit(name: 'Reach out to a friend',  progress: '2/7', done: false),
    _Habit(name: 'Walk before studying',   progress: '3/7', done: true),
  ];

  void _toggle(int i) => setState(() => _habits[i] = _habits[i].copyWith(done: !_habits[i].done));

  @override
  Widget build(BuildContext context) {
    final done  = _habits.where((h) => h.done).length;
    final total = _habits.length;
    final pct   = done / total;

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: MindfulColors.bg,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: MindfulColors.ink2),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Goals & habits',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          centerTitle: true,
          pinned: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Focus card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [MindfulColors.accent50, MindfulColors.accent100],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("This week's focus", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                    color: MindfulColors.accentDeep, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                const Text('Protect my sleep', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600,
                    color: MindfulColors.ink)),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: pct, minHeight: 7,
                    backgroundColor: MindfulColors.bg2,
                    valueColor: const AlwaysStoppedAnimation(MindfulColors.accent),
                  ),
                ),
                const SizedBox(height: 8),
                Text('$done of $total habits today — keep it up.',
                    style: const TextStyle(fontSize: 14, color: MindfulColors.accentDeep)),
              ]),
            ),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Habits', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                  color: MindfulColors.ink3, letterSpacing: 0.5)),
              const Text('tap to mark today', style: TextStyle(fontSize: 12, color: MindfulColors.ink3)),
            ]),
            const SizedBox(height: 10),
            ..._habits.asMap().entries.map((e) => _HabitTile(
              habit: e.value, onToggle: () => _toggle(e.key),
            )),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add a habit'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                foregroundColor: MindfulColors.ink2,
                side: const BorderSide(color: MindfulColors.bg2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
            ),
          ])),
        ),
      ]),
    );
  }
}

class _Habit {
  final String name, progress;
  final bool done;
  const _Habit({required this.name, required this.progress, required this.done});
  _Habit copyWith({bool? done}) => _Habit(name: name, progress: progress, done: done ?? this.done);
}

class _HabitTile extends StatelessWidget {
  final _Habit habit;
  final VoidCallback onToggle;
  const _HabitTile({required this.habit, required this.onToggle});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onToggle,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 30, height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: habit.done ? MindfulColors.accent : Colors.transparent,
            border: habit.done ? null : Border.all(color: MindfulColors.bg2, width: 2),
          ),
          child: habit.done
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(habit.name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: MindfulColors.ink))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(border: Border.all(color: MindfulColors.bg2),
              borderRadius: BorderRadius.circular(999)),
          child: Text(habit.progress,
              style: const TextStyle(fontSize: 12, color: MindfulColors.ink3, fontWeight: FontWeight.w600)),
        ),
      ]),
    ),
  );
}
