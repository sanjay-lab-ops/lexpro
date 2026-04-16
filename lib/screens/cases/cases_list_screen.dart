import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';
import '../../widgets/common_widgets.dart';
import 'case_detail_screen.dart';
import 'add_case_screen.dart';

class CasesListScreen extends StatefulWidget {
  const CasesListScreen({super.key});

  @override
  State<CasesListScreen> createState() => _CasesListScreenState();
}

class _CasesListScreenState extends State<CasesListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  CaseType? _filterType;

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

  List<LegalCase> _getFilteredCases(List<LegalCase> cases, {CaseStatus? status}) {
    return cases.where((c) {
      final matchSearch = _searchQuery.isEmpty ||
          c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.caseNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.clientName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchStatus = status == null || c.status == status;
      final matchType = _filterType == null || c.caseType == _filterType;
      return matchSearch && matchStatus && matchType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cases'),
        backgroundColor: AppColors.navyDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Active'),
            Tab(text: 'Disposed'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search cases, clients, case numbers...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Consumer<CasesProvider>(
              builder: (_, cp, __) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCasesList(_getFilteredCases(cp.cases)),
                    _buildCasesList(_getFilteredCases(cp.cases,
                        status: CaseStatus.active)),
                    _buildCasesList(_getFilteredCases(cp.cases,
                        status: CaseStatus.disposed)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddCaseScreen()),
        ),
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDark,
        icon: const Icon(Icons.add),
        label: Text('New Case', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildCasesList(List<LegalCase> cases) {
    if (cases.isEmpty) {
      return EmptyState(
        icon: '⚖️',
        title: 'No Cases Found',
        subtitle: _searchQuery.isNotEmpty
            ? 'No cases match your search.'
            : 'Add your first case to get started.',
        buttonText: _searchQuery.isEmpty ? 'Add Case' : null,
        onButton: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddCaseScreen()),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: cases.length,
      itemBuilder: (_, i) => _buildCaseCard(cases[i], i),
    );
  }

  Widget _buildCaseCard(LegalCase c, int index) {
    final pendingTasks = c.tasks.where((t) => t.status != TaskStatus.completed).length;
    final pendingDocs = c.documents.where((d) => !d.isObtained).length;

    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _confirmDelete(c),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            label: 'Delete',
            borderRadius: BorderRadius.circular(14),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: c.id)),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
            border: c.isUrgent
                ? Border.all(color: AppColors.error.withOpacity(0.4), width: 1.5)
                : Border.all(color: Colors.transparent),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                decoration: BoxDecoration(
                  color: AppColors.navyDark.withOpacity(0.04),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Text(
                      c.caseNumber,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const Spacer(),
                    CaseTypeBadge(caseType: c.caseType),
                    const SizedBox(width: 6),
                    StatusBadge(status: c.status),
                    if (c.isUrgent) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.priority_high, color: AppColors.error, size: 16),
                    ],
                  ],
                ),
              ),

              // Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          c.clientName,
                          style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.account_balance_outlined, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            c.court,
                            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (c.nextHearingDate != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.navy.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event, size: 16, color: AppColors.navy),
                            const SizedBox(width: 6),
                            Text(
                              'Next Hearing: ${DateFormat('EEE, dd MMM yyyy').format(c.nextHearingDate!)}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                            const Spacer(),
                            HearingCountdown(hearingDate: c.nextHearingDate!),
                          ],
                        ),
                      ),
                    ],
                    if (pendingTasks > 0 || pendingDocs > 0) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (pendingTasks > 0)
                            _buildPillChip(
                              '$pendingTasks task${pendingTasks > 1 ? 's' : ''} pending',
                              AppColors.warning,
                              Icons.task_outlined,
                            ),
                          if (pendingTasks > 0 && pendingDocs > 0) const SizedBox(width: 6),
                          if (pendingDocs > 0)
                            _buildPillChip(
                              '$pendingDocs doc${pendingDocs > 1 ? 's' : ''} needed',
                              AppColors.error,
                              Icons.description_outlined,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 60).ms).slideY(begin: 0.05);
  }

  Widget _buildPillChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter Cases', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text('Case Type', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CaseType.values.map((t) => ChoiceChip(
                label: Text(t.label),
                selected: _filterType == t,
                onSelected: (v) {
                  setState(() => _filterType = v ? t : null);
                  Navigator.pop(context);
                },
              )).toList(),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  _filterType = null;
                });
                Navigator.pop(context);
              },
              child: Text('Clear Filters', style: GoogleFonts.poppins(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(LegalCase c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Case', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to delete "${c.title}"? This cannot be undone.',
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<CasesProvider>().deleteCase(c.id);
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
