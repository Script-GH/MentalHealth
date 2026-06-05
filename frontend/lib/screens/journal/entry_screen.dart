import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';

class EntryScreen extends StatelessWidget {
  final Map<String, dynamic> entry;
  const EntryScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final mood  = entry['mood'] as int;
    final energy = entry['energy'] as int;
    final date  = DateTime.tryParse(entry['created_at'] ?? '') ?? DateTime.now();
    final tags  = (entry['tags'] as String).split(',').where((t) => t.trim().isNotEmpty).toList();
    final notes = (entry['notes'] as String?)?.trim() ?? '';
    final reflection = (entry['ai_reflection'] as String?)?.trim() ?? '';

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: MindfulColors.bg,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: MindfulColors.ink2),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(DateFormat('EEE, MMM d').format(date),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          centerTitle: true,
          pinned: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 60),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Mood + energy header
            Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle, color: MindfulColors.moodColor(mood)),
                child: Center(child: Text(MindfulColors.moodLabel(mood)[0],
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 22))),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${MindfulColors.moodLabel(mood)} · $energy/10',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: MindfulColors.ink)),
                Text(DateFormat('h:mm a').format(date),
                    style: const TextStyle(fontSize: 13, color: MindfulColors.ink3)),
              ]),
            ]),
            // Tags
            if (tags.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 6, children: tags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: MindfulColors.accent50,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(t, style: const TextStyle(fontSize: 13, color: MindfulColors.accentDeep,
                    fontWeight: FontWeight.w500)),
              )).toList()),
            ],
            Divider(height: 32, color: MindfulColors.bg2),
            // Journal notes
            if (notes.isNotEmpty) ...[
              Text(notes, style: GoogleFonts.newsreader(
                  fontSize: 19, color: MindfulColors.ink, height: 1.6)),
              const SizedBox(height: 24),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text('No notes written for this entry.',
                    style: const TextStyle(color: MindfulColors.ink3, fontStyle: FontStyle.italic, fontSize: 15)),
              ),
            // AI reflection
            if (reflection.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: MindfulColors.accent50, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome_rounded, size: 15, color: MindfulColors.accentDeep),
                    const SizedBox(width: 6),
                    const Text('pattern noticed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: MindfulColors.accentDeep, letterSpacing: 0.4)),
                  ]),
                  const SizedBox(height: 8),
                  Text(reflection, style: GoogleFonts.newsreader(
                      fontSize: 16, fontStyle: FontStyle.italic, color: MindfulColors.accentDeep, height: 1.4)),
                ]),
              ),
          ])),
        ),
      ]),
    );
  }
}
