import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../theme/app_theme.dart';
import '../providers/reminders_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'cases/cases_list_screen.dart';
import 'clients/clients_list_screen.dart';
import 'calendar/calendar_screen.dart';
import 'reminders/reminders_screen.dart';
import 'profile/profile_screen.dart';
import 'ai_assistant/ai_assistant_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    CasesListScreen(),
    ClientsListScreen(),
    CalendarScreen(),
    RemindersScreen(),
    AIAssistantScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Consumer<RemindersProvider>(
        builder: (_, rp, __) => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -4)),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Home'),
                  _navItem(1, Icons.gavel_outlined, Icons.gavel, 'Cases'),
                  _navItem(2, Icons.people_outline, Icons.people, 'Clients'),
                  _navItem(3, Icons.calendar_month_outlined, Icons.calendar_month, 'Calendar'),
                  _reminderNavItem(rp.unreadCount),
                  _navItem(5, Icons.auto_awesome_outlined, Icons.auto_awesome, 'LexAI'),
                  _navItem(6, Icons.person_outline, Icons.person, 'Profile'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.navy.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? AppColors.navy : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reminderNavItem(int unreadCount) {
    final isActive = _currentIndex == 4;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = 4),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.navy.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              unreadCount > 0
                  ? badges.Badge(
                      badgeContent: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                      badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.error),
                      child: Icon(
                        isActive ? Icons.notifications : Icons.notifications_outlined,
                        color: isActive ? AppColors.navy : AppColors.textSecondary,
                        size: 22,
                      ),
                    )
                  : Icon(
                      isActive ? Icons.notifications : Icons.notifications_outlined,
                      color: isActive ? AppColors.navy : AppColors.textSecondary,
                      size: 22,
                    ),
              const SizedBox(height: 3),
              Text(
                'Alerts',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
