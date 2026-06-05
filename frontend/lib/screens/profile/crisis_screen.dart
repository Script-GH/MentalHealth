import 'package:flutter/material.dart';
import '../../theme.dart';

class CrisisScreen extends StatelessWidget {
  const CrisisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: MindfulColors.bg,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: MindfulColors.ink2),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Support',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          centerTitle: true,
          pinned: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Hero card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: MindfulColors.accent100, borderRadius: BorderRadius.circular(22)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("You're not alone.", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600,
                    color: MindfulColors.ink)),
                SizedBox(height: 8),
                Text(
                  "If things feel overwhelming or unsafe, reach out now. "
                  "This page is always one tap from your home screen.",
                  style: TextStyle(fontSize: 15, color: MindfulColors.accentDeep, height: 1.5),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            // Call button
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.phone_rounded, size: 20),
              label: const Text('Call a crisis line'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                backgroundColor: MindfulColors.ink,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
              label: const Text('Text a counselor'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                foregroundColor: MindfulColors.ink,
                side: const BorderSide(color: MindfulColors.bg2, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
            ),
            const SizedBox(height: 10),
            // Campus link
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: MindfulColors.accent100),
                  child: const Icon(Icons.school_outlined, size: 20, color: MindfulColors.accentDeep),
                ),
                const SizedBox(width: 14),
                const Expanded(child: Text('Campus wellbeing center',
                    style: TextStyle(fontWeight: FontWeight.w500, color: MindfulColors.ink, fontSize: 15))),
                const Icon(Icons.chevron_right_rounded, color: MindfulColors.ink3),
              ]),
            ),
            const SizedBox(height: 24),
            // Quick exercises
            const Text('Right now, try', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: MindfulColors.ink3, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            Row(children: [
              _ExerciseCard(icon: Icons.air_rounded, title: 'Breathing', duration: '2 min'),
              const SizedBox(width: 12),
              _ExerciseCard(icon: Icons.spa_rounded, title: 'Grounding', duration: '3 min'),
            ]),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.phone_outlined, size: 14, color: MindfulColors.ink3),
              const SizedBox(width: 6),
              Flexible(child: Text(
                'In immediate danger? Call your local emergency number.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: MindfulColors.ink3),
              )),
            ]),
          ])),
        ),
      ]),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final IconData icon;
  final String title, duration;
  const _ExerciseCard({required this.icon, required this.title, required this.duration});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: MindfulColors.accent50),
          child: Icon(icon, size: 26, color: MindfulColors.accentDeep),
        ),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: MindfulColors.ink)),
        Text('$duration · guided', style: const TextStyle(fontSize: 12, color: MindfulColors.ink3)),
      ]),
    ),
  );
}
