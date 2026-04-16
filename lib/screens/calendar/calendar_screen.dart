import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';
import '../../widgets/common_widgets.dart';
import '../cases/case_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Hearing Calendar'),
        backgroundColor: AppColors.navyDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () => setState(() {
              _focusedDay = DateTime.now();
              _selectedDay = DateTime.now();
            }),
          ),
        ],
      ),
      body: Consumer<CasesProvider>(
        builder: (_, cp, __) {
          return Column(
            children: [
              // Calendar
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: _calendarFormat,
                  onFormatChanged: (f) => setState(() => _calendarFormat = f),
                  onDaySelected: (selected, focused) => setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  }),
                  onPageChanged: (focused) => setState(() => _focusedDay = focused),
                  eventLoader: (day) => cp.getCasesForDate(day),
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    selectedDecoration: const BoxDecoration(
                      color: AppColors.navy,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    defaultTextStyle: GoogleFonts.poppins(fontSize: 13),
                    weekendTextStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.error),
                    selectedTextStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                    todayTextStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonTextStyle: GoogleFonts.poppins(fontSize: 12),
                    titleTextStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                    formatButtonDecoration: BoxDecoration(
                      border: Border.all(color: AppColors.navy),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    leftChevronIcon: const Icon(Icons.chevron_left, color: AppColors.navy),
                    rightChevronIcon: const Icon(Icons.chevron_right, color: AppColors.navy),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    weekendStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.error),
                  ),
                ),
              ),

              // Selected day cases
              Expanded(
                child: _buildSelectedDayCases(cp),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSelectedDayCases(CasesProvider cp) {
    final cases = cp.getCasesForDate(_selectedDay);
    final isToday = isSameDay(_selectedDay, DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isToday ? AppColors.error.withOpacity(0.1) : AppColors.navy.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isToday ? AppColors.error.withOpacity(0.3) : AppColors.navy.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event, size: 14, color: isToday ? AppColors.error : AppColors.navy),
                    const SizedBox(width: 6),
                    Text(
                      isToday ? 'Today' : DateFormat('EEEE, d MMMM').format(_selectedDay),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isToday ? AppColors.error : AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                cases.isEmpty ? 'No hearings' : '${cases.length} hearing${cases.length > 1 ? 's' : ''}',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),

        if (cases.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_available, size: 48, color: AppColors.textSecondary.withOpacity(0.4)),
                  const SizedBox(height: 8),
                  Text(
                    'No hearings on this day',
                    style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: cases.length,
              itemBuilder: (_, i) => _buildHearingCard(cases[i], i),
            ),
          ),
      ],
    );
  }

  Widget _buildHearingCard(LegalCase c, int index) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: c.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: c.isUrgent ? Border.all(color: AppColors.error.withOpacity(0.4)) : null,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 56,
              decoration: BoxDecoration(
                color: _caseTypeColor(c.caseType),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CaseTypeBadge(caseType: c.caseType),
                      const SizedBox(width: 6),
                      StatusBadge(status: c.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(c.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('${c.caseNumber} • ${c.clientName}', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                  if (c.courtRoom != null)
                    Text(c.courtRoom!, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.navy, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 60).ms);
  }

  Color _caseTypeColor(CaseType type) {
    switch (type) {
      case CaseType.civil: return const Color(0xFF8B5CF6);
      case CaseType.criminal: return const Color(0xFFEF4444);
      case CaseType.family: return const Color(0xFFEC4899);
      case CaseType.property: return const Color(0xFF10B981);
      case CaseType.labour: return const Color(0xFF3B82F6);
      case CaseType.consumer: return const Color(0xFFF59E0B);
      case CaseType.constitutional: return const Color(0xFF0D1B2A);
      case CaseType.revenue: return const Color(0xFF6366F1);
      case CaseType.other: return const Color(0xFF6B7280);
    }
  }
}
