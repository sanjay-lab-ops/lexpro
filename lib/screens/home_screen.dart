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
import 'scanner/document_scanner_screen.dart';
import 'scanner/case_entry_template_screen.dart';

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
      floatingActionButton: _currentIndex <= 1
          ? FloatingActionButton(
              heroTag: 'scan_fab',
              backgroundColor: AppColors.navyDark,
              onPressed: () => _showScanMenu(context),
              child: const Icon(Icons.document_scanner, color: AppColors.gold),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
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
                  _navItem(3, Icons.calendar_month_outlined, Icons.calendar_month, 'Cal'),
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

  void _showScanMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text('Document Tools', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ListTile(
              leading: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.document_scanner, color: Colors.white, size: 22),
              ),
              title: Text('Scan Document', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text('Take photo → auto-read case info', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentScannerScreen()));
              },
            ),
            ListTile(
              leading: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.upload_file, color: AppColors.navyDark, size: 22),
              ),
              title: Text('Upload Document', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text('Pick PDF or image from phone storage', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentScannerScreen()));
              },
            ),
            const SizedBox(height: 8),
          ],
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
