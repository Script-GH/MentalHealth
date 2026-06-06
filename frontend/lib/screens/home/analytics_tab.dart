import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

class AnalyticsTab extends StatefulWidget {
  const AnalyticsTab({super.key});

  @override
  State<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<AnalyticsTab> {
  Map<String, dynamic>? _summary;
  List<dynamic> _history = [];
  Map<String, dynamic>? _insights;
  bool _loading = true;
  String _range = 'Week';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiService.getAnalyticsSummary(),
        ApiService.getCheckInHistory(),
        ApiService.getAnalyticsInsights(),
      ]);
      setState(() {
        _summary = results[0];
        _history = (results[1] as Map)['check_ins'] ?? [];
        _insights = results[2];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final summary = _summary ?? {};
    final avgMood = (summary['avg_mood'] as num?)?.toDouble() ?? 0;
    final avgEnergy = (summary['avg_energy'] as num?)?.toDouble() ?? 0;
    final avgStress = (summary['avg_stress'] as num?)?.toDouble() ?? 0;
    final weekly = List<int>.from(summary['weekly_moods'] ?? List.filled(7, 0));
    final trend = summary['mood_trend'] ?? 'stable';
    final lifts = List<Map>.from(_insights?['lifts_you'] ?? []);
    final weighs = List<Map>.from(_insights?['weighs_on_you'] ?? []);

    // Build last-30-day history for calendar
    final calMap = <int, int>{};
    for (final ci in _history) {
      final d = DateTime.tryParse(ci['created_at'] ?? '');
      if (d != null) {
        final diff = DateTime.now().difference(d).inDays;
        if (diff < 30) calMap[diff] = ci['mood'] as int;
      }
    }

    // Line chart spots (last 14)
    final reversed = _history.reversed.toList();
    final spots = <FlSpot>[];
    for (int i = 0; i < reversed.length && i < 14; i++) {
      spots.add(FlSpot(i.toDouble(), (reversed[i]['mood'] as int).toDouble()));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 16, 20, 0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Insights', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 4),
              const Text('how you\'ve been',
                  style: TextStyle(fontSize: 13, color: MindfulColors.ink3)),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          sliver: SliverList(
              delegate: SliverChildListDelegate([
            // Week/Month toggle
            _SegControl(
                value: _range,
                options: const ['Week', 'Month'],
                onChange: (v) => setState(() => _range = v)),
            const SizedBox(height: 14),
            // Avg stats row
            Row(children: [
              _MiniStat(
                  label: 'Avg mood',
                  value: avgMood.toStringAsFixed(1),
                  color: MindfulColors.moodColor(avgMood.round().clamp(1, 5))),
              const SizedBox(width: 10),
              _MiniStat(
                  label: 'Avg energy',
                  value: avgEnergy.toStringAsFixed(1),
                  color: MindfulColors.accent),
              const SizedBox(width: 10),
              _MiniStat(
                  label: 'Avg stress',
                  value: avgStress.toStringAsFixed(1),
                  color: MindfulColors.m2),
            ]),
            const SizedBox(height: 14),
            // Mood trend card
            if (spots.length > 1) ...[
              _MoodTrendCard(spots: spots, trend: trend),
              const SizedBox(height: 14),
            ],
            // Weekly bars OR monthly calendar
            if (_range == 'Week')
              _WeeklyChart(weekly: weekly)
            else
              _MonthCalendar(calMap: calMap),
            const SizedBox(height: 14),
            // Lifts you
            if (lifts.isNotEmpty) ...[
              _InfluenceCard(
                  title: 'What tends to lift you',
                  items: lifts,
                  positive: true),
              const SizedBox(height: 14),
            ],
            // Weighs on you
            if (weighs.isNotEmpty) ...[
              _InfluenceCard(
                  title: 'What tends to weigh on you',
                  items: weighs,
                  positive: false),
              const SizedBox(height: 14),
            ],
            // History list
            if (_history.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Center(
                    child: Text(
                        'No check-ins yet.\nComplete your first check-in to see insights.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: MindfulColors.ink3,
                            fontSize: 15,
                            height: 1.5))),
              )
            else
              _HistoryList(history: _history),
          ])),
        ),
      ]),
    );
  }
}

// ── Segmented control ───────────────────────────────────────────

class _SegControl extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChange;
  const _SegControl(
      {required this.value, required this.options, required this.onChange});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: MindfulColors.bg2, borderRadius: BorderRadius.circular(999)),
        child: Row(
            children: options.map((o) {
          final on = o == value;
          return Expanded(
              child: GestureDetector(
            onTap: () => onChange(o),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: on ? MindfulColors.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: on
                    ? [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6)
                      ]
                    : [],
              ),
              child: Center(
                  child: Text(o,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: on ? MindfulColors.ink : MindfulColors.ink3,
                      ))),
            ),
          ));
        }).toList()),
      );
}

// ── Mini stat tile ──────────────────────────────────────────────

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
          child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
            color: MindfulColors.surface,
            borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: MindfulColors.ink3,
                  letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        ]),
      ));
}

// ── Mood trend line card ────────────────────────────────────────

class _MoodTrendCard extends StatelessWidget {
  final List<FlSpot> spots;
  final String trend;
  const _MoodTrendCard({required this.spots, required this.trend});

  @override
  Widget build(BuildContext context) {
    final (trendLabel, trendIcon) = trend == 'improving'
        ? ('trending up', Icons.trending_up_rounded)
        : trend == 'declining'
            ? ('trending down', Icons.trending_down_rounded)
            : ('steady', Icons.trending_flat_rounded);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: MindfulColors.surface,
          borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Mood trend', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Icon(trendIcon, size: 16, color: MindfulColors.accentDeep),
          const SizedBox(width: 4),
          Text(trendLabel,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: MindfulColors.accentDeep)),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          height: 110,
          child: LineChart(LineChartData(
            minY: 0.5,
            maxY: 5.5,
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.35,
                color: MindfulColors.accent,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, pct, bar, idx) => FlDotCirclePainter(
                    radius: idx == spots.length - 1 ? 5 : 3,
                    color: idx == spots.length - 1
                        ? MindfulColors.accent
                        : MindfulColors.surface,
                    strokeColor: MindfulColors.accent,
                    strokeWidth: 2.5,
                  ),
                ),
                belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        MindfulColors.accent.withOpacity(0.18),
                        MindfulColors.accent.withOpacity(0)
                      ],
                    )),
              )
            ],
          )),
        ),
        const SizedBox(height: 10),
        Text(
          trend == 'improving'
              ? "You've felt steadier recently. Whatever you're doing — it's working."
              : trend == 'declining'
                  ? "Things have felt heavier lately. Be gentle with yourself."
                  : "You've been holding steady. Small consistency counts.",
          style: GoogleFonts.newsreader(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: MindfulColors.ink2,
              height: 1.45),
        ),
      ]),
    );
  }
}

// ── Weekly bar chart ────────────────────────────────────────────

class _WeeklyChart extends StatelessWidget {
  final List<int> weekly;
  const _WeeklyChart({required this.weekly});

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: MindfulColors.surface,
          borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('This week', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: BarChart(BarChartData(
            maxY: 5,
            minY: 0,
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(days[v.toInt()],
                      style: const TextStyle(
                          fontSize: 11, color: MindfulColors.ink3)),
                ),
              )),
            ),
            barGroups: List.generate(7, (i) {
              final val = weekly.length > i ? weekly[i].toDouble() : 0;
              return BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: (val == 0 ? 0.25 : val).toDouble(),
                  color: val == 0
                      ? MindfulColors.bg2
                      : MindfulColors.moodColor(val.round()),
                  width: 22,
                  borderRadius: BorderRadius.circular(7),
                )
              ]);
            }),
          )),
        ),
      ]),
    );
  }
}

// ── Monthly calendar heatmap ────────────────────────────────────

class _MonthCalendar extends StatelessWidget {
  final Map<int, int> calMap; // days ago → mood level
  const _MonthCalendar({required this.calMap});

  @override
  Widget build(BuildContext context) {
    const weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final now = DateTime.now();
    // Start from the beginning of the current month
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final startWeekday = firstOfMonth.weekday % 7; // 0=Sun
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: MindfulColors.surface,
          borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Your month', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          // Legend
          Row(children: [
            const Text('low ',
                style: TextStyle(fontSize: 11, color: MindfulColors.ink3)),
            ...List.generate(
                5,
                (i) => Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                          color: MindfulColors.moodColor(i + 1),
                          borderRadius: BorderRadius.circular(3)),
                    )),
            const Text(' good',
                style: TextStyle(fontSize: 11, color: MindfulColors.ink3)),
          ]),
        ]),
        const SizedBox(height: 14),
        // Day-of-week header
        Row(
            children: weekDays
                .map((d) => Expanded(
                        child: Center(
                      child: Text(d,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: MindfulColors.ink3)),
                    )))
                .toList()),
        const SizedBox(height: 8),
        // Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, mainAxisSpacing: 5, crossAxisSpacing: 5),
          itemCount: startWeekday + daysInMonth,
          itemBuilder: (_, idx) {
            if (idx < startWeekday) return const SizedBox();
            final day = idx - startWeekday + 1;
            final daysAgo = now.day - day;
            final mood = calMap[daysAgo];
            return Container(
              decoration: BoxDecoration(
                color: mood != null
                    ? MindfulColors.moodColor(mood)
                    : MindfulColors.bg2,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                  child: Text('$day',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: mood != null
                            ? Colors.white.withOpacity(0.85)
                            : MindfulColors.ink3,
                      ))),
            );
          },
        ),
      ]),
    );
  }
}

// ── Lifts/weighs card ───────────────────────────────────────────

class _InfluenceCard extends StatelessWidget {
  final String title;
  final List<Map> items;
  final bool positive;
  const _InfluenceCard(
      {required this.title, required this.items, required this.positive});

  static const _icons = {
    'Exercise': Icons.directions_run_rounded,
    'Sleep': Icons.bedtime_outlined,
    'Friends': Icons.people_outline_rounded,
    'Family': Icons.home_outlined,
    'Health': Icons.favorite_outline_rounded,
    'School': Icons.school_outlined,
    'Work': Icons.work_outline_rounded,
    'Money': Icons.account_balance_wallet_outlined,
    'Alone time': Icons.self_improvement_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final bg = positive ? MindfulColors.accent100 : const Color(0xFFFFEDE8);
    final color = positive ? MindfulColors.m4 : MindfulColors.m1;
    final chip = positive ? '↑ mood' : '↓ mood';
    final chipBg = positive
        ? MindfulColors.accent.withOpacity(0.15)
        : MindfulColors.m1.withOpacity(0.12);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: MindfulColors.surface,
          borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...items.asMap().entries.map((e) {
          final tag = e.value['tag'] as String;
          final icon = _icons[tag] ?? Icons.label_outline_rounded;
          final last = e.key == items.length - 1;
          return Column(children: [
            Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10), color: bg),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(tag,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: MindfulColors.ink,
                          fontSize: 15))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: chipBg, borderRadius: BorderRadius.circular(999)),
                child: Text(chip,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
            ]),
            if (!last) Divider(height: 18, color: MindfulColors.bg2),
          ]);
        }),
      ]),
    );
  }
}

// ── History list ────────────────────────────────────────────────

class _HistoryList extends StatelessWidget {
  final List<dynamic> history;
  const _HistoryList({required this.history});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Recent check-ins',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...history.take(10).map((ci) {
          final mood = ci['mood'] as int;
          final date =
              DateTime.tryParse(ci['created_at'] ?? '') ?? DateTime.now();
          final tags = (ci['tags'] as String)
              .split(',')
              .where((t) => t.trim().isNotEmpty)
              .toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: MindfulColors.surface,
                borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: MindfulColors.moodColor(mood)),
                child: Center(
                    child: Text(MindfulColors.moodLabel(mood)[0],
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700))),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Text(MindfulColors.moodLabel(mood),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: MindfulColors.ink)),
                      const Spacer(),
                      Text(DateFormat('MMM d').format(date),
                          style: const TextStyle(
                              fontSize: 12, color: MindfulColors.ink3)),
                    ]),
                    if (tags.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(tags.join(' · '),
                              style: const TextStyle(
                                  fontSize: 12, color: MindfulColors.ink3))),
                    if ((ci['ai_reflection'] as String?)?.isNotEmpty == true)
                      Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text('"${ci['ai_reflection']}"',
                              style: GoogleFonts.newsreader(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: MindfulColors.ink2,
                                  height: 1.3),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis)),
                  ])),
            ]),
          );
        }),
      ]);
}
