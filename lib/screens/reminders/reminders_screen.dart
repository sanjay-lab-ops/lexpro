import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/reminders_provider.dart';
import '../../providers/cases_provider.dart';
import '../../models/reminder_model.dart';
import '../../models/case_model.dart';
import '../../widgets/common_widgets.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reminders'),
        backgroundColor: AppColors.navyDark,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Today'),
            Tab(text: 'Overdue'),
          ],
        ),
      ),
      body: Consumer<RemindersProvider>(
        builder: (_, rp, __) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(rp.activeReminders, 'No upcoming reminders', '🔔'),
              _buildList(rp.todayReminders, 'No reminders for today', '✅'),
              _buildList(rp.overdueReminders, 'No overdue reminders', '🎉'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReminderSheet(context),
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDark,
        icon: const Icon(Icons.add_alarm),
        label: Text('Add Reminder', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildList(List<Reminder> reminders, String emptyMsg, String emptyIcon) {
    if (reminders.isEmpty) {
      return EmptyState(icon: emptyIcon, title: emptyMsg, subtitle: 'You\'re all caught up!');
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: reminders.length,
      itemBuilder: (_, i) => _buildReminderCard(reminders[i], i),
    );
  }

  Widget _buildReminderCard(Reminder r, int index) {
    final typeColors = {
      ReminderType.hearing: AppColors.navy,
      ReminderType.documentDeadline: AppColors.warning,
      ReminderType.clientMeeting: AppColors.info,
      ReminderType.courtFee: AppColors.success,
      ReminderType.taskDue: AppColors.burgundy,
      ReminderType.general: AppColors.textSecondary,
    };

    final color = typeColors[r.type]!;
    final isOverdue = r.isOverdue;
    final isToday = r.isToday;

    return Consumer<RemindersProvider>(
      builder: (_, rp, __) => Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => rp.dismiss(r.id),
              backgroundColor: AppColors.textSecondary,
              foregroundColor: Colors.white,
              icon: Icons.close,
              label: 'Dismiss',
              borderRadius: const BorderRadius.only(topRight: Radius.circular(14), bottomRight: Radius.circular(14)),
            ),
            SlidableAction(
              onPressed: (_) => rp.deleteReminder(r.id),
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              icon: Icons.delete_outline,
              label: 'Delete',
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () => rp.markAsRead(r.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border(left: BorderSide(color: color, width: 5)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(r.type.icon, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          r.title,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: r.isRead ? FontWeight.w500 : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!r.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.description,
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          r.type.label,
                          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: color),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (r.caseName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            r.caseName!,
                            style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.navy),
                          ),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 13,
                            color: isOverdue ? AppColors.error : isToday ? AppColors.warning : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOverdue
                                ? 'Overdue - ${DateFormat('dd MMM').format(r.dateTime)}'
                                : isToday
                                    ? 'Today ${DateFormat('hh:mm a').format(r.dateTime)}'
                                    : DateFormat('dd MMM, hh:mm a').format(r.dateTime),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isOverdue ? AppColors.error : isToday ? AppColors.warning : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 60).ms).slideY(begin: 0.05);
  }

  void _showAddReminderSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    ReminderType type = ReminderType.hearing;
    DateTime date = DateTime.now().add(const Duration(days: 1));
    TimeOfDay time = const TimeOfDay(hour: 10, minute: 0);
    String? selectedCaseId;
    String? selectedCaseName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (_, setState2) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text('New Reminder', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),

              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *', prefixIcon: Icon(Icons.title))),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description_outlined)), maxLines: 2),
              const SizedBox(height: 12),

              // Type selector
              Text('Type', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ReminderType.values.map((t) => GestureDetector(
                    onTap: () => setState2(() => type = t),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: type == t ? AppColors.navy : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: type == t ? AppColors.navy : AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Text(t.icon),
                          const SizedBox(width: 4),
                          Text(t.label, style: GoogleFonts.poppins(fontSize: 12, color: type == t ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Date & Time
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) setState2(() => date = d);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.divider), borderRadius: BorderRadius.circular(12), color: AppColors.background),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Text(DateFormat('dd MMM yyyy').format(date), style: GoogleFonts.poppins(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: time);
                        if (t != null) setState2(() => time = t);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.divider), borderRadius: BorderRadius.circular(12), color: AppColors.background),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Text(time.format(context), style: GoogleFonts.poppins(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Link case (optional)
              const SizedBox(height: 12),
              Consumer<CasesProvider>(
                builder: (_, cp, __) => DropdownButtonFormField<String>(
                  value: selectedCaseId,
                  decoration: InputDecoration(
                    labelText: 'Link to Case (Optional)',
                    prefixIcon: const Icon(Icons.gavel),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('None')),
                    ...cp.cases.map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text('${c.caseNumber} - ${c.clientName}', overflow: TextOverflow.ellipsis),
                    )),
                  ],
                  onChanged: (v) {
                    setState2(() {
                      selectedCaseId = v;
                      selectedCaseName = v != null ? cp.getCaseById(v)?.caseNumber : null;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                    final rp = context.read<RemindersProvider>();
                    rp.addReminder(Reminder(
                      id: rp.generateId(),
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      type: type,
                      dateTime: dateTime,
                      caseId: selectedCaseId,
                      caseName: selectedCaseName,
                    ));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Reminder added!', style: GoogleFonts.poppins()), backgroundColor: AppColors.success),
                    );
                  },
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: Text('Set Reminder', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
