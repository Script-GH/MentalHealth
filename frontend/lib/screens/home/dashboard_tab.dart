import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import '../profile/crisis_screen.dart';

class DashboardTab extends StatefulWidget {
  final VoidCallback onLogout;
  final VoidCallback onCheckIn;
  const DashboardTab({super.key, required this.onLogout, required this.onCheckIn});

  @override
  State<DashboardTab> createState() => DashboardTabState();
}

class DashboardTabState extends State<DashboardTab> {
  Map<String, dynamic>? _summary;
  Map<String, dynamic>? _me;
  List<dynamic> _recentCheckIns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> reload() => _load();

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.getMe(),
        ApiService.getAnalyticsSummary(),
        ApiService.getCheckInHistory(),
      ]);
      setState(() {
        _me = results[0];
        _summary = results[1];
        _recentCheckIns = (results[2] as Map)['check_ins'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final name = _me?['name'] ?? 'there';
    final summary = _summary ?? {};
    final streak  = summary['streak'] ?? 0;
    final total   = summary['total_check_ins'] ?? 0;
    final weekly  = List<int>.from(summary['weekly_moods'] ?? [0, 0, 0, 0, 0, 0, 0]);
    final topTags = List<String>.from(summary['top_tags'] ?? []);
    final trend   = summary['mood_trend'] ?? 'stable';
    final last    = _recentCheckIns.isNotEmpty ? _recentCheckIns.first : null;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('EEEE, MMM d').format(DateTime.now()),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: MindfulColors.ink3, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  RichText(text: TextSpan(
                    style: Theme.of(context).textTheme.displayLarge,
                    children: [
                      TextSpan(text: '$_greeting,\n'),
                      TextSpan(text: name, style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  )),
                ])),
                GestureDetector(
                  onTap: () => _showMenu(context),
                  child: CircleAvatar(
                    radius: 22, backgroundColor: MindfulColors.accent100,
                    child: Text(name[0].toUpperCase(),
                        style: const TextStyle(color: MindfulColors.accentDeep,
                            fontWeight: FontWeight.w700, fontSize: 18)),
                  ),
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // Check-in hero card with mood orbs
              _CheckInCard(onTap: widget.onCheckIn, onMoodTap: widget.onCheckIn),
              const SizedBox(height: 14),
              // Streak + count tiles
              Row(children: [
                Expanded(child: _StatTile(icon: Icons.local_fire_department_rounded,
                    iconColor: MindfulColors.m2, value: '$streak', label: 'day streak')),
                const SizedBox(width: 12),
                Expanded(child: _StatTile(icon: Icons.check_circle_outline_rounded,
                    iconColor: MindfulColors.accent, value: '$total', label: 'check-ins')),
              ]),
              const SizedBox(height: 14),
              // Weekly mood bars
              if (total > 0) ...[
                _WeekCard(weekly: weekly, trend: trend),
                const SizedBox(height: 14),
              ],
              // Breathing nudge
              _NudgeCard(onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CrisisScreen()))),
              const SizedBox(height: 14),
              // Recent reflection
              if (last != null) ...[
                _RecentReflectionCard(checkIn: last),
                const SizedBox(height: 14),
              ],
              // Top themes
              if (topTags.isNotEmpty) ...[
                _TagsCard(tags: topTags),
                const SizedBox(height: 14),
              ],
            ])),
          ),
        ]),
      ),
    );
  }

  void _showMenu(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.logout_rounded),
          title: const Text('Sign out'),
          onTap: () { Navigator.pop(ctx); widget.onLogout(); },
        ),
      ])),
    );
  }
}

// ── Check-in hero card with inline mood orbs ────────────────────

class _CheckInCard extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onMoodTap;
  const _CheckInCard({required this.onTap, required this.onMoodTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [MindfulColors.accent50, MindfulColors.accent100],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('How are you, really?', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text("You haven't checked in today. It only takes a moment.",
            style: const TextStyle(fontSize: 14, color: MindfulColors.ink2)),
        const SizedBox(height: 16),
        // Mood orbs row — tap any to start check-in
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(5, (i) {
          final level = i + 1;
          return GestureDetector(
            onTap: onMoodTap,
            child: Column(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MindfulColors.moodColor(level),
                  boxShadow: [BoxShadow(
                    color: MindfulColors.moodColor(level).withOpacity(0.30),
                    blurRadius: 8, offset: const Offset(0, 3),
                  )],
                ),
              ),
              const SizedBox(height: 5),
              Text(MindfulColors.moodLabel(level),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: MindfulColors.ink2)),
            ]),
          );
        })),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Start a check-in'),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, size: 17),
          ]),
        ),
      ]),
    );
  }
}

// ── Stat tile ───────────────────────────────────────────────────

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value, label;
  const _StatTile({required this.icon, required this.iconColor, required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      Icon(icon, color: iconColor, size: 26),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: MindfulColors.ink)),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: MindfulColors.ink3)),
      ]),
    ]),
  );
}

// ── Weekly mood bars ────────────────────────────────────────────

class _WeekCard extends StatelessWidget {
  final List<int> weekly;
  final String trend;
  const _WeekCard({required this.weekly, required this.trend});

  @override
  Widget build(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final (trendLabel, trendColor) = trend == 'improving'
        ? ('Improving', MindfulColors.accent)
        : trend == 'declining'
            ? ('Needs attention', MindfulColors.m2)
            : ('Stable', MindfulColors.ink3);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('This week', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: MindfulColors.accent50, borderRadius: BorderRadius.circular(999)),
            child: Text(trendLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: trendColor)),
          ),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          height: 72,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final val = weekly.length > i ? weekly[i] : 0;
              final h = val == 0 ? 8.0 : (val / 5) * 56 + 8;
              return Expanded(child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300 + i * 40),
                    height: h,
                    decoration: BoxDecoration(
                      color: val == 0 ? MindfulColors.bg2 : MindfulColors.moodColor(val),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(days[i], style: const TextStyle(fontSize: 11, color: MindfulColors.ink3)),
                ]),
              ));
            }),
          ),
        ),
      ]),
    );
  }
}

// ── Breathing nudge card ────────────────────────────────────────

class _NudgeCard extends StatelessWidget {
  final VoidCallback onTap;
  const _NudgeCard({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MindfulColors.surface2, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: MindfulColors.accent100),
          child: const Icon(Icons.air_rounded, size: 24, color: MindfulColors.accentDeep),
        ),
        const SizedBox(width: 14),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Feeling tense?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: MindfulColors.ink)),
          Text('A 2-minute breathing reset', style: TextStyle(fontSize: 13, color: MindfulColors.ink3)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: MindfulColors.ink3),
      ]),
    ),
  );
}

// ── Recent reflection card ──────────────────────────────────────

class _RecentReflectionCard extends StatelessWidget {
  final Map<String, dynamic> checkIn;
  const _RecentReflectionCard({required this.checkIn});

  @override
  Widget build(BuildContext context) {
    final mood  = checkIn['mood'] as int;
    final tags  = (checkIn['tags'] as String).split(',').where((t) => t.trim().isNotEmpty).toList();
    final notes = checkIn['notes'] as String? ?? '';
    final reflection = checkIn['ai_reflection'] as String? ?? '';
    final date  = DateTime.tryParse(checkIn['created_at'] ?? '') ?? DateTime.now();
    final isToday = date.day == DateTime.now().day;
    final dateStr = isToday ? 'Today' : DateFormat('EEE, MMM d').format(date);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Recent reflection', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: MindfulColors.ink3, letterSpacing: 0.5)),
        Text('All', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
            color: MindfulColors.accentDeep)),
      ]),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: MindfulColors.moodColor(mood)),
            child: Center(child: Text(MindfulColors.moodLabel(mood)[0],
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              reflection.isNotEmpty ? reflection : (notes.isNotEmpty ? notes : 'No notes'),
              style: const TextStyle(fontSize: 14, color: MindfulColors.ink, height: 1.4),
              maxLines: 2, overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              '$dateStr${tags.isNotEmpty ? ' · ${tags.join(', ')}' : ''}',
              style: const TextStyle(fontSize: 12, color: MindfulColors.ink3),
            ),
          ])),
        ]),
      ),
    ]);
  }
}

// ── Tags card ───────────────────────────────────────────────────

class _TagsCard extends StatelessWidget {
  final List<String> tags;
  const _TagsCard({required this.tags});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Common themes', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: tags.map((t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: MindfulColors.accent50, borderRadius: BorderRadius.circular(999)),
        child: Text(t, style: const TextStyle(fontSize: 13, color: MindfulColors.accentDeep,
            fontWeight: FontWeight.w500)),
      )).toList()),
    ]),
  );
}
