import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import '../chat/chat_screen.dart';
import '../journal/journal_screen.dart';
import '../profile/profile_screen.dart';
import 'dashboard_tab.dart';
import 'analytics_tab.dart';
import 'check_in_sheet.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 0=Today 1=Journal 2=Insights 3=Chat/Profile — FAB is center trigger, not a tab
  int _tab = 0;
  final _dashKey = GlobalKey<DashboardTabState>();

  Future<void> _logout() async {
    await ApiService.clearToken();
    widget.onLogout();
  }

  void _openCheckIn() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CheckInSheet(),
    );
    if (result == true) _dashKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          DashboardTab(
              key: _dashKey, onLogout: _logout, onCheckIn: _openCheckIn),
          const ChatScreen(),
          const AnalyticsTab(),
          ProfileScreen(onLogout: _logout),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        selected: _tab,
        onSelect: (i) => setState(() => _tab = i),
        onFab: _openCheckIn,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onFab;
  const _BottomNav(
      {required this.selected, required this.onSelect, required this.onFab});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MindfulColors.surface,
        border: Border(top: BorderSide(color: MindfulColors.bg2, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Today',
                  index: 0,
                  selected: selected,
                  onTap: onSelect),
              _NavItem(
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble_rounded,
                  label: 'Chat',
                  index: 1,
                  selected: selected,
                  onTap: onSelect),
              // Centre FAB
              Expanded(
                child: GestureDetector(
                  onTap: onFab,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MindfulColors.accent,
                            boxShadow: [
                              BoxShadow(
                                  color: MindfulColors.accent.withOpacity(0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 26),
                        ),
                      ]),
                ),
              ),
              _NavItem(
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart_rounded,
                  label: 'Insights',
                  index: 2,
                  selected: selected,
                  onTap: onSelect),
              _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'You',
                  index: 3,
                  selected: selected,
                  onTap: onSelect),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final int index, selected;
  final ValueChanged<int> onTap;
  const _NavItem(
      {required this.icon,
      required this.activeIcon,
      required this.label,
      required this.index,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final on = index == selected;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(on ? activeIcon : icon,
              color: on ? MindfulColors.accent : MindfulColors.ink3, size: 23),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: on ? MindfulColors.accent : MindfulColors.ink3,
              )),
        ]),
      ),
    );
  }
}
