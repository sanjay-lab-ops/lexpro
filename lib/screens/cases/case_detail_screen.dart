import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';
import '../../widgets/common_widgets.dart';

class CaseDetailScreen extends StatefulWidget {
  final String caseId;

  const CaseDetailScreen({super.key, required this.caseId});

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CasesProvider>(
      builder: (_, cp, __) {
        final c = cp.getCaseById(widget.caseId);
        if (c == null) return const Scaffold(body: Center(child: Text('Case not found')));

        return Scaffold(
          backgroundColor: AppColors.background,
          body: NestedScrollView(
            headerSliverBuilder: (_, innerBoxScrolled) => [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: AppColors.navyDark,
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    icon: Icon(
                      c.isUrgent ? Icons.star : Icons.star_border,
                      color: c.isUrgent ? AppColors.gold : Colors.white70,
                    ),
                    onPressed: () {
                      final updated = LegalCase(
                        id: c.id, caseNumber: c.caseNumber, title: c.title,
                        clientId: c.clientId, clientName: c.clientName,
                        caseType: c.caseType, status: c.status, court: c.court,
                        judge: c.judge, opposingParty: c.opposingParty,
                        opposingAdvocate: c.opposingAdvocate, filingDate: c.filingDate,
                        nextHearingDate: c.nextHearingDate, courtRoom: c.courtRoom,
                        description: c.description, documents: c.documents,
                        tasks: c.tasks, hearingHistory: c.hearingHistory,
                        stageHistory: c.stageHistory,
                        notes: c.notes, isUrgent: !c.isUrgent,
                      );
                      cp.updateCase(updated);
                    },
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (v) => _handleMenu(v, c, cp),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'status', child: Text('Update Status')),
                      const PopupMenuItem(value: 'hearing', child: Text('Add Hearing Date')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete Case')),
                    ],
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.gradientNavy,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                CaseTypeBadge(caseType: c.caseType),
                                const SizedBox(width: 8),
                                StatusBadge(status: c.status),
                                if (c.isUrgent) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text('URGENT',
                                        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.title,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.caseNumber,
                              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.goldLight),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.gold,
                  labelColor: AppColors.gold,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Progress'),
                    Tab(text: 'Documents'),
                    Tab(text: 'Tasks'),
                    Tab(text: 'History'),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverview(c),
                _buildProgress(c, cp),
                _buildDocuments(c, cp),
                _buildTasks(c, cp),
                _buildHistory(c),
              ],
            ),
          ),
          floatingActionButton: _buildFAB(c, cp),
        );
      },
    );
  }

  Widget _buildOverview(LegalCase c) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (c.nextHearingDate != null)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navy, AppColors.navy.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.event, color: AppColors.gold, size: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next Hearing', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60)),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(c.nextHearingDate!),
                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    if (c.courtRoom != null)
                      Text(c.courtRoom!, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                  ],
                ),
                const Spacer(),
                HearingCountdown(hearingDate: c.nextHearingDate!),
              ],
            ),
          ).animate().fadeIn(),

        _infoCard('Case Details', [
          _infoRow('Client', c.clientName, Icons.person_outline),
          _infoRow('Court', c.court, Icons.account_balance_outlined),
          if (c.judge != null) _infoRow('Judge', c.judge!, Icons.gavel),
          _infoRow('Filed On', DateFormat('dd MMM yyyy').format(c.filingDate), Icons.calendar_today_outlined),
        ]),

        const SizedBox(height: 12),

        if (c.opposingParty != null || c.opposingAdvocate != null)
          _infoCard('Opposing Party', [
            if (c.opposingParty != null) _infoRow('Party', c.opposingParty!, Icons.people_outline),
            if (c.opposingAdvocate != null) _infoRow('Advocate', c.opposingAdvocate!, Icons.gavel),
          ]),

        if (c.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          _infoCard('Case Description', [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(c.description, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary, height: 1.6)),
            ),
          ]),
        ],

        if (c.notes != null && c.notes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _infoCard('Notes', [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(c.notes!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
            ),
          ]),
        ],

        const SizedBox(height: 20),

        // Quick stats
        Row(
          children: [
            Expanded(child: _statCard('${c.tasks.length}', 'Total Tasks', AppColors.info, Icons.task_alt)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('${c.documents.length}', 'Documents', AppColors.success, Icons.folder_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('${c.hearingHistory.length}', 'Hearings', AppColors.navy, Icons.history)),
          ],
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _infoCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildDocuments(LegalCase c, CasesProvider cp) {
    final obtained = c.documents.where((d) => d.isObtained).length;
    final total = c.documents.length;
    final progress = total == 0 ? 0.0 : obtained / total;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Progress
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Document Progress', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                  Text('$obtained/$total obtained', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.background,
                  valueColor: AlwaysStoppedAnimation(progress == 1.0 ? AppColors.success : AppColors.info),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (c.documents.isEmpty)
          const EmptyState(icon: '📄', title: 'No Documents', subtitle: 'Add required documents for this case.'),

        ...c.documents.asMap().entries.map((e) {
          final doc = e.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: doc.isObtained
                    ? AppColors.success.withOpacity(0.3)
                    : AppColors.error.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: doc.isObtained
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    doc.isObtained ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: doc.isObtained ? AppColors.success : AppColors.error,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.name, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700)),
                      Text(doc.description, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                      if (doc.isFiled)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Filed in Court', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    _docToggle('Obtained', doc.isObtained, () {
                      doc.isObtained = !doc.isObtained;
                      cp.updateCase(c);
                      setState(() {});
                    }),
                    const SizedBox(height: 4),
                    _docToggle('Filed', doc.isFiled, () {
                      doc.isFiled = !doc.isFiled;
                      cp.updateCase(c);
                      setState(() {});
                    }),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: (e.key * 60).ms);
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _docToggle(String label, bool value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: value ? AppColors.success.withOpacity(0.1) : AppColors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: value ? AppColors.success.withOpacity(0.4) : AppColors.divider),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: value ? AppColors.success : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTasks(LegalCase c, CasesProvider cp) {
    final pending = c.tasks.where((t) => t.status == TaskStatus.pending).toList();
    final inProgress = c.tasks.where((t) => t.status == TaskStatus.inProgress).toList();
    final completed = c.tasks.where((t) => t.status == TaskStatus.completed).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (c.tasks.isEmpty)
          const EmptyState(icon: '✅', title: 'No Tasks', subtitle: 'Add preparation tasks for this case.'),
        if (pending.isNotEmpty) ...[
          _taskSection('Pending', pending, c, cp),
          const SizedBox(height: 12),
        ],
        if (inProgress.isNotEmpty) ...[
          _taskSection('In Progress', inProgress, c, cp),
          const SizedBox(height: 12),
        ],
        if (completed.isNotEmpty)
          _taskSection('Completed', completed, c, cp),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _taskSection(String title, List<CaseTask> tasks, LegalCase c, CasesProvider cp) {
    final colors = {
      'Pending': AppColors.warning,
      'In Progress': AppColors.info,
      'Completed': AppColors.success,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: colors[title], shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 8),
        ...tasks.map((task) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  task.status = task.status == TaskStatus.completed
                      ? TaskStatus.pending
                      : TaskStatus.completed;
                  cp.updateCase(c);
                  setState(() {});
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: task.status == TaskStatus.completed
                        ? AppColors.success
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.status == TaskStatus.completed
                          ? AppColors.success
                          : AppColors.textSecondary.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: task.status == TaskStatus.completed
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: task.status == TaskStatus.completed
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        decoration: task.status == TaskStatus.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (task.dueDate != null)
                      Text(
                        'Due: ${DateFormat('dd MMM yyyy').format(task.dueDate!)}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: task.dueDate!.isBefore(DateTime.now()) && task.status != TaskStatus.completed
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              PriorityIndicator(priority: task.priority),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildProgress(LegalCase c, CasesProvider cp) {
    final allStages = CaseStage.values;
    final currentIdx = allStages.indexOf(c.currentStage);
    final now = DateTime.now();

    // Summary stats
    final totalExpected = allStages
        .where((s) => s != CaseStage.decided)
        .fold(0, (sum, s) => sum + s.expectedDays);

    Color healthColor;
    String healthLabel;
    switch (c.stageHealthLevel) {
      case 0:
        healthColor = AppColors.success;
        healthLabel = 'On Track';
        break;
      case 1:
        healthColor = AppColors.warning;
        healthLabel = 'Delayed';
        break;
      default:
        healthColor = AppColors.error;
        healthLabel = 'Critical Delay';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Summary Banner ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.navyDark, AppColors.navy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.timeline, color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  Text('Case Timeline',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: healthColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: healthColor.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: healthColor, size: 8),
                        const SizedBox(width: 5),
                        Text(healthLabel,
                            style: GoogleFonts.poppins(
                                color: healthColor, fontSize: 11, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _statPill('Case Age', c.caseAgeFriendly, AppColors.gold),
                  const SizedBox(width: 10),
                  _statPill('Stage', '${currentIdx + 1}/${allStages.length}', AppColors.info),
                  const SizedBox(width: 10),
                  _statPill('In Stage', '${c.daysInCurrentStage}d', c.stageHealthColor),
                ],
              ),
              const SizedBox(height: 12),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (currentIdx + 1) / allStages.length,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(AppColors.gold),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${c.currentStage.label} — ${((currentIdx + 1) / allStages.length * 100).toInt()}% complete',
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.05),

        const SizedBox(height: 20),

        // ── Warning Banner if delayed ──
        if (c.stageHealthLevel > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.stageHealthColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.stageHealthColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: c.stageHealthColor, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    c.stageHealthLevel == 1
                        ? '⏱ Case has been in "${c.currentStage.shortLabel}" for ${c.daysInCurrentStage} days. Expected: ${c.currentStage.expectedDays} days. Follow up with court.'
                        : '🚨 Severe delay! ${c.daysInCurrentStage} days in "${c.currentStage.shortLabel}" (expected ${c.currentStage.expectedDays} days). Consider filing an application for expeditious disposal.',
                    style: GoogleFonts.poppins(fontSize: 12, color: c.stageHealthColor, height: 1.5),
                  ),
                ),
              ],
            ),
          ),

        // ── Stage Timeline ──
        Text('Stage-by-Stage Progress',
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 12),

        ...allStages.asMap().entries.map((entry) {
          final idx = entry.key;
          final stage = entry.value;
          final isCompleted = idx < currentIdx;
          final isCurrent = idx == currentIdx;
          final isPending = idx > currentIdx;

          // Find stage entry from history
          final StageEntry? stageEntry = c.stageHistory.where((s) => s.stage == stage).isNotEmpty
              ? c.stageHistory.firstWhere((s) => s.stage == stage)
              : null;

          // Days spent at this stage
          int? daysSpent;
          if (stageEntry != null) {
            if (isCompleted) {
              final nextEntry = c.stageHistory.length > idx + 1 ? c.stageHistory[idx + 1] : null;
              if (nextEntry != null) {
                daysSpent = nextEntry.enteredOn.difference(stageEntry.enteredOn).inDays;
              }
            } else if (isCurrent) {
              daysSpent = now.difference(stageEntry.enteredOn).inDays;
            }
          }

          // Delay status for this stage
          Color stageColor;
          if (isCompleted) {
            if (daysSpent != null && stage.expectedDays > 0) {
              if (daysSpent <= stage.expectedDays) stageColor = AppColors.success;
              else if (daysSpent <= stage.expectedDays * 2) stageColor = AppColors.warning;
              else stageColor = AppColors.error;
            } else {
              stageColor = AppColors.success;
            }
          } else if (isCurrent) {
            stageColor = c.stageHealthColor;
          } else {
            stageColor = AppColors.divider;
          }

          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline connector
                  Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isPending ? AppColors.background : stageColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isPending ? AppColors.divider : stageColor,
                            width: isCurrent ? 2.5 : 1.5,
                          ),
                        ),
                        child: Icon(
                          stage.icon,
                          size: 18,
                          color: isPending ? AppColors.textSecondary.withOpacity(0.4) : stageColor,
                        ),
                      ),
                      if (idx < allStages.length - 1)
                        Container(
                          width: 2,
                          height: 48,
                          color: isCompleted ? stageColor.withOpacity(0.4) : AppColors.divider,
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // Stage content
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 0),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? stageColor.withOpacity(0.05)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: isCurrent
                            ? Border.all(color: stageColor.withOpacity(0.3))
                            : Border.all(color: Colors.transparent),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  stage.label,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                                    color: isPending ? AppColors.textSecondary : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isCurrent)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: stageColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text('CURRENT',
                                      style: GoogleFonts.poppins(
                                          color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                                ),
                              if (isCompleted)
                                Icon(Icons.check_circle, color: stageColor, size: 18),
                            ],
                          ),
                          if (stageEntry != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Started: ${DateFormat('dd MMM yyyy').format(stageEntry.enteredOn)}',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                          if (daysSpent != null && stage.expectedDays > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  isCurrent ? '${daysSpent}d so far' : '${daysSpent}d',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: stageColor,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  ' / expected ${stage.expectedDays}d',
                                  style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
                                ),
                                if (isCompleted && daysSpent > stage.expectedDays) ...[
                                  const SizedBox(width: 4),
                                  Text(
                                    '+${daysSpent - stage.expectedDays}d over',
                                    style: GoogleFonts.poppins(fontSize: 10, color: AppColors.error),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          if (stageEntry != null && stageEntry.notes.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              stageEntry.notes,
                              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
                            ),
                          ],
                          if (isPending && stage.expectedDays > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Expected duration: ~${stage.expectedDays} days',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary.withOpacity(0.5)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (idx < allStages.length - 1) const SizedBox(height: 0),
            ],
          );
        }),

        const SizedBox(height: 16),

        // ── Advance Stage Button ──
        if (c.currentStage != CaseStage.decided)
          ElevatedButton.icon(
            onPressed: () => _advanceStage(c, cp),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: Text(
              'Advance to Next Stage',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ),

        const SizedBox(height: 60),
      ],
    );
  }

  Widget _statPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(value,
              style: GoogleFonts.poppins(color: color, fontSize: 13, fontWeight: FontWeight.w800)),
          Text(label,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 9)),
        ],
      ),
    );
  }

  void _advanceStage(LegalCase c, CasesProvider cp) {
    final allStages = CaseStage.values;
    final currentIdx = allStages.indexOf(c.currentStage);
    if (currentIdx >= allStages.length - 1) return;

    final nextStage = allStages[currentIdx + 1];
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Advance to Next Stage', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(nextStage.icon, color: AppColors.navy, size: 20),
                const SizedBox(width: 8),
                Text(nextStage.label,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'e.g. Adjourned 3 times, Order passed...',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () {
              c.stageHistory.add(StageEntry(
                stage: nextStage,
                enteredOn: DateTime.now(),
                notes: notesCtrl.text.trim(),
              ));
              cp.updateCase(c);
              setState(() {});
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Case advanced to: ${nextStage.label}',
                    style: GoogleFonts.poppins()),
                backgroundColor: AppColors.success,
              ));
            },
            child: Text('Advance', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(LegalCase c) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (c.hearingHistory.isEmpty)
          const EmptyState(icon: '📋', title: 'No Hearing History', subtitle: 'Past hearing records will appear here.'),
        ...c.hearingHistory.reversed.toList().asMap().entries.map((e) {
          final h = e.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${c.hearingHistory.length - e.key}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (e.key < c.hearingHistory.length - 1)
                      Container(width: 2, height: 40, color: AppColors.divider),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('dd MMMM yyyy').format(h.date),
                          style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        Text(
                          h.purpose,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        if (h.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(h.notes, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary, height: 1.5)),
                        ],
                        if (h.orderPassed != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.gavel, size: 14, color: AppColors.gold),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    h.orderPassed!,
                                    style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget? _buildFAB(LegalCase c, CasesProvider cp) {
    switch (_tabController.index) {
      case 2: // Documents
        return FloatingActionButton(
          onPressed: () => _addDocument(c, cp),
          child: const Icon(Icons.add),
        );
      case 3: // Tasks
        return FloatingActionButton(
          onPressed: () => _addTask(c, cp),
          child: const Icon(Icons.add),
        );
      case 4: // History
        return FloatingActionButton(
          onPressed: () => _addHearing(c, cp),
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }

  void _addDocument(LegalCase c, CasesProvider cp) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Document', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Document Name')),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                c.documents.add(CaseDocument(
                  id: cp.generateId(),
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                ));
                cp.updateCase(c);
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: Text('Add', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _addTask(LegalCase c, CasesProvider cp) {
    final titleCtrl = TextEditingController();
    TaskPriority priority = TaskPriority.medium;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (_, setState2) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add Task', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Task Title')),
              const SizedBox(height: 12),
              Text('Priority', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: TaskPriority.values.map((p) => ChoiceChip(
                  label: Text(p.name.toUpperCase()),
                  selected: priority == p,
                  onSelected: (v) => setState2(() => priority = p),
                )).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  c.tasks.add(CaseTask(
                    id: cp.generateId(),
                    title: titleCtrl.text.trim(),
                    priority: priority,
                  ));
                  cp.updateCase(c);
                  setState(() {});
                  Navigator.pop(context);
                }
              },
              child: Text('Add', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _addHearing(LegalCase c, CasesProvider cp) {
    final purposeCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (_, setState2) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add Hearing Record', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (d != null) setState2(() => selectedDate = d);
                },
              ),
              TextField(controller: purposeCtrl, decoration: const InputDecoration(labelText: 'Purpose / Outcome')),
              const SizedBox(height: 8),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
            ElevatedButton(
              onPressed: () {
                if (purposeCtrl.text.trim().isNotEmpty) {
                  c.hearingHistory.add(HearingEntry(
                    id: cp.generateId(),
                    date: selectedDate,
                    purpose: purposeCtrl.text.trim(),
                    notes: notesCtrl.text.trim(),
                  ));
                  cp.updateCase(c);
                  setState(() {});
                  Navigator.pop(context);
                }
              },
              child: Text('Add', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenu(String action, LegalCase c, CasesProvider cp) {
    switch (action) {
      case 'status':
        _updateStatus(c, cp);
        break;
      case 'hearing':
        _setNextHearing(c, cp);
        break;
      case 'delete':
        _confirmDelete(c, cp);
        break;
    }
  }

  void _updateStatus(LegalCase c, CasesProvider cp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Update Status', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: CaseStatus.values.map((s) => ListTile(
            leading: StatusBadge(status: s),
            onTap: () {
              final updated = LegalCase(
                id: c.id, caseNumber: c.caseNumber, title: c.title,
                clientId: c.clientId, clientName: c.clientName,
                caseType: c.caseType, status: s, court: c.court,
                judge: c.judge, opposingParty: c.opposingParty,
                opposingAdvocate: c.opposingAdvocate, filingDate: c.filingDate,
                nextHearingDate: c.nextHearingDate, courtRoom: c.courtRoom,
                description: c.description, documents: c.documents,
                tasks: c.tasks, hearingHistory: c.hearingHistory,
                stageHistory: c.stageHistory,
                notes: c.notes, isUrgent: c.isUrgent,
              );
              cp.updateCase(updated);
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _setNextHearing(LegalCase c, CasesProvider cp) async {
    final date = await showDatePicker(
      context: context,
      initialDate: c.nextHearingDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date != null) {
      final updated = LegalCase(
        id: c.id, caseNumber: c.caseNumber, title: c.title,
        clientId: c.clientId, clientName: c.clientName,
        caseType: c.caseType, status: c.status, court: c.court,
        judge: c.judge, opposingParty: c.opposingParty,
        opposingAdvocate: c.opposingAdvocate, filingDate: c.filingDate,
        nextHearingDate: date, courtRoom: c.courtRoom,
        description: c.description, documents: c.documents,
        tasks: c.tasks, hearingHistory: c.hearingHistory,
        stageHistory: c.stageHistory,
        notes: c.notes, isUrgent: c.isUrgent,
      );
      cp.updateCase(updated);
    }
  }

  void _confirmDelete(LegalCase c, CasesProvider cp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Case', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('This action cannot be undone.', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () {
              cp.deleteCase(c.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text('Delete', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }
}
