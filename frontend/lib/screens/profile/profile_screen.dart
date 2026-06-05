import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import 'goals_screen.dart';
import 'crisis_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _me;
  Map<String, dynamic>? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([ApiService.getMe(), ApiService.getAnalyticsSummary()]);
      setState(() { _me = results[0]; _summary = results[1]; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final name  = _me?['name'] ?? '';
    final joined = _me?['created_at'] != null
        ? DateTime.tryParse(_me!['created_at']) : null;
    final joinStr = joined != null ? 'Joined ${_monthName(joined.month)}' : 'New member';
    final total = _summary?['total_check_ins'] ?? 0;
    final streak = _summary?['streak'] ?? 0;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 0),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('You', style: Theme.of(context).textTheme.displayLarge),
                IconButton(icon: const Icon(Icons.tune_rounded, color: MindfulColors.ink2), onPressed: () {}),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // Profile card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  CircleAvatar(
                    radius: 30, backgroundColor: MindfulColors.accent100,
                    child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: MindfulColors.accentDeep)),
                  ),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: MindfulColors.ink)),
                    Text(joinStr, style: const TextStyle(fontSize: 13, color: MindfulColors.ink3)),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              // Stats row
              Container(
                decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  _StatCell(value: '$streak', label: 'streak'),
                  _divider(),
                  _StatCell(value: '$total', label: 'entries'),
                  _divider(),
                  _StatCell(value: '—', label: 'habits'),
                ]),
              ),
              const SizedBox(height: 14),
              // Primary settings
              _SettingsGroup(items: [
                _SettingsRow(icon: Icons.track_changes_rounded, tint: MindfulColors.accent100,
                    label: 'Goals & habits', detail: 'Coming soon',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen()))),
                _SettingsRow(icon: Icons.notifications_outlined, label: 'Reminders', detail: '8:30 PM'),
                _SettingsRow(icon: Icons.favorite_outline_rounded, label: 'Mood scale', detail: '5 levels', last: true),
              ]),
              const SizedBox(height: 12),
              // Privacy
              _SettingsGroup(items: [
                _SettingsRow(icon: Icons.lock_outline_rounded, label: 'Privacy & data', detail: 'Locked'),
                _SettingsRow(icon: Icons.shield_outlined, label: 'Export my data', last: true),
              ]),
              const SizedBox(height: 12),
              // Support
              _SettingsGroup(items: [
                _SettingsRow(icon: Icons.phone_outlined, tint: const Color(0xFFFFEDE8),
                    label: 'Crisis support',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrisisScreen()))),
                _SettingsRow(icon: Icons.chat_bubble_outline_rounded, label: 'Help & FAQ', last: true),
              ]),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () async { await ApiService.clearToken(); widget.onLogout(); },
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  foregroundColor: MindfulColors.m1,
                ),
                child: const Text('Log out', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ])),
          ),
        ]),
      ),
    );
  }

  static String _monthName(int m) => const ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];
}

class _StatCell extends StatelessWidget {
  final String value, label;
  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: MindfulColors.ink)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: MindfulColors.ink3)),
    ]),
  ));
}

Widget _divider() => Container(width: 1, height: 40, color: MindfulColors.bg2);

class _SettingsGroup extends StatelessWidget {
  final List<_SettingsRow> items;
  const _SettingsGroup({required this.items});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    decoration: BoxDecoration(color: MindfulColors.surface, borderRadius: BorderRadius.circular(22)),
    child: Column(children: items),
  );
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color? tint;
  final String label;
  final String? detail;
  final VoidCallback? onTap;
  final bool last;

  const _SettingsRow({required this.icon, this.tint, required this.label,
      this.detail, this.onTap, this.last = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
                color: tint ?? MindfulColors.bg2),
            child: Icon(icon, size: 18, color: MindfulColors.ink2),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w500, color: MindfulColors.ink, fontSize: 15))),
          if (detail != null)
            Text(detail!, style: const TextStyle(fontSize: 13, color: MindfulColors.ink3)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: MindfulColors.ink3, size: 18),
        ]),
      ),
      if (!last) Divider(height: 1, color: MindfulColors.bg2),
    ]),
  );
}
