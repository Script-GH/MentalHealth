import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import 'entry_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<dynamic> _all = [];
  String _filter = 'All';
  bool _loading = true;

  static const _filters = ['All', 'This week', 'By mood', 'By tag'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getCheckInHistory();
      setState(() { _all = data['check_ins'] ?? []; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  List<dynamic> get _filtered {
    switch (_filter) {
      case 'This week':
        final cutoff = DateTime.now().subtract(const Duration(days: 7));
        return _all.where((ci) {
          final d = DateTime.tryParse(ci['created_at'] ?? '');
          return d != null && d.isAfter(cutoff);
        }).toList();
      case 'By mood':
        return [..._all]..sort((a, b) => (b['mood'] as int).compareTo(a['mood'] as int));
      case 'By tag':
        return [..._all]..sort((a, b) => (a['tags'] as String).compareTo(b['tags'] as String));
      default:
        return _all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filtered;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 0),
              child: Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Journal', style: Theme.of(context).textTheme.displayLarge),
                  Text('${_all.length} entries', style: const TextStyle(fontSize: 13, color: MindfulColors.ink3)),
                ]),
                const Spacer(),
                IconButton(icon: const Icon(Icons.search_rounded, color: MindfulColors.ink2), onPressed: () {}),
              ]),
            ),
          ),
          // Filter chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: _filters.map((f) {
                  final on = f == _filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: on ? MindfulColors.accent : MindfulColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: on ? MindfulColors.accent : MindfulColors.bg2),
                        ),
                        child: Text(f, style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: on ? Colors.white : MindfulColors.ink2,
                        )),
                      ),
                    ),
                  );
                }).toList()),
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (entries.isEmpty)
            SliverFillRemaining(child: Center(child: Text(
              'No entries yet.\nStart your first check-in!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: MindfulColors.ink3, fontSize: 15, height: 1.5),
            )))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
              sliver: SliverList(delegate: SliverChildBuilderDelegate(
                (_, i) => _EntryCard(entry: entries[i],
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => EntryScreen(entry: entries[i])))),
                childCount: entries.length,
              )),
            ),
        ]),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final Map<String, dynamic> entry;
  final VoidCallback onTap;
  const _EntryCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mood  = entry['mood'] as int;
    final date  = DateTime.tryParse(entry['created_at'] ?? '') ?? DateTime.now();
    final tags  = (entry['tags'] as String).split(',').where((t) => t.trim().isNotEmpty).toList();
    final text  = (entry['notes'] as String?)?.trim().isNotEmpty == true
        ? entry['notes'] as String
        : entry['ai_reflection'] as String? ?? '';
    final isToday = date.day == DateTime.now().day && date.month == DateTime.now().month;
    final dateStr = isToday ? 'Today · ${DateFormat('h:mm a').format(date)}'
        : DateFormat('EEE, MMM d').format(date);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(shape: BoxShape.circle, color: MindfulColors.moodColor(mood)),
              child: Center(child: Text(MindfulColors.moodLabel(mood)[0],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(dateStr,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: MindfulColors.ink))),
            const Icon(Icons.chevron_right_rounded, color: MindfulColors.ink3, size: 18),
          ]),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(text,
                style: GoogleFonts.newsreader(fontSize: 15, color: MindfulColors.ink, height: 1.45),
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, children: tags.map((t) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: MindfulColors.bg2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(t, style: const TextStyle(fontSize: 12, color: MindfulColors.ink3,
                  fontWeight: FontWeight.w500)),
            )).toList()),
          ],
        ]),
      ),
    );
  }
}
