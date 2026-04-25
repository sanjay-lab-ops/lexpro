import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _advocateName = 'Advocate';
  String _firmName = 'Your Law Firm';
  String _enrollment = 'Karnataka State Bar Council';
  String _practiceAreas = 'Civil, Criminal, Family, Property, Revenue';
  String _officeAddress = 'High Court of Karnataka, Bengaluru - 560001';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _advocateName = prefs.getString('profile_name') ?? 'Advocate';
      _firmName = prefs.getString('profile_firm') ?? 'Your Law Firm';
      _enrollment = prefs.getString('profile_enrollment') ?? 'Karnataka State Bar Council';
      _practiceAreas = prefs.getString('profile_areas') ?? 'Civil, Criminal, Family, Property, Revenue';
      _officeAddress = prefs.getString('profile_address') ?? 'High Court of Karnataka, Bengaluru - 560001';
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', _advocateName);
    await prefs.setString('profile_firm', _firmName);
    await prefs.setString('profile_enrollment', _enrollment);
    await prefs.setString('profile_areas', _practiceAreas);
    await prefs.setString('profile_address', _officeAddress);
  }

  void _showEditProfile() {
    final nameC = TextEditingController(text: _advocateName);
    final firmC = TextEditingController(text: _firmName);
    final enrollC = TextEditingController(text: _enrollment);
    final areasC = TextEditingController(text: _practiceAreas);
    final addrC = TextEditingController(text: _officeAddress);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text('Edit Profile', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _field('Your Name', nameC, Icons.person_outline),
              _field('Firm / Office Name', firmC, Icons.business_outlined),
              _field('Bar Enrollment', enrollC, Icons.verified_outlined),
              _field('Practice Areas', areasC, Icons.gavel_outlined),
              _field('Office Address', addrC, Icons.location_on_outlined),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _advocateName = nameC.text.trim().isEmpty ? 'Advocate' : nameC.text.trim();
                    _firmName = firmC.text.trim().isEmpty ? 'Your Law Firm' : firmC.text.trim();
                    _enrollment = enrollC.text.trim();
                    _practiceAreas = areasC.text.trim();
                    _officeAddress = addrC.text.trim();
                  });
                  _saveProfile();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Save', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18),
        ),
        style: GoogleFonts.poppins(fontSize: 13),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<CasesProvider>(
        builder: (_, cp, __) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 230,
                pinned: true,
                backgroundColor: AppColors.navyDark,
                foregroundColor: Colors.white,
                title: const Text('Profile & Analytics'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.gold),
                    tooltip: 'Edit Profile',
                    onPressed: _showEditProfile,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: AppColors.gradientNavy, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 44),
                          // Avatar with initials
                          Stack(
                            children: [
                              Container(
                                width: 86,
                                height: 86,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: AppColors.gradientGold),
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.5), blurRadius: 20, spreadRadius: 2)],
                                ),
                                child: Center(
                                  child: Text(
                                    _advocateName.isNotEmpty ? _advocateName[0].toUpperCase() : 'A',
                                    style: GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.navyDark),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: GestureDetector(
                                  onTap: _showEditProfile,
                                  child: Container(
                                    width: 26, height: 26,
                                    decoration: BoxDecoration(color: AppColors.navyDark, shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.gold, width: 1.5)),
                                    child: const Icon(Icons.edit, size: 13, color: AppColors.gold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(_advocateName, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                          Text(_firmName, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.goldLight, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text('Advocate | High Court of Karnataka', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white38)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(cp),
                      const SizedBox(height: 24),
                      _buildCaseStatusChart(cp),
                      const SizedBox(height: 24),
                      _buildCaseTypeBreakdown(cp),
                      const SizedBox(height: 24),
                      _buildWinLossCard(cp),
                      const SizedBox(height: 24),
                      _buildOfficeInfo(),
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(CasesProvider cp) {
    final won = cp.cases.where((c) => c.status == CaseStatus.won).length;
    final lost = cp.cases.where((c) => c.status == CaseStatus.lost).length;
    final total = won + lost;
    final winRate = total == 0 ? 0 : ((won / total) * 100).round();

    final stats = [
      ('Total Cases', '${cp.cases.length}', AppColors.navy, Icons.gavel),
      ('Active', '${cp.activeCases.length}', AppColors.info, Icons.pending_actions),
      ('Win Rate', '$winRate%', AppColors.success, Icons.emoji_events),
      ('Urgent', '${cp.urgentCases.length}', AppColors.error, Icons.priority_high),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: stats.map((s) {
        final (label, value, color, icon) = s;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: color.withOpacity(0.12), blurRadius: 10, offset: const Offset(0, 3))],
            border: Border.all(color: color.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
                  Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCaseStatusChart(CasesProvider cp) {
    final byStatus = cp.casesByStatus;
    final total = cp.cases.length;
    if (total == 0) return const SizedBox.shrink();

    final colors = [AppColors.info, AppColors.warning, AppColors.textSecondary, AppColors.success, AppColors.success, AppColors.error];
    final sections = CaseStatus.values.asMap().entries
        .where((e) => (byStatus[e.value] ?? 0) > 0)
        .map((e) => PieChartSectionData(
              value: (byStatus[e.value] ?? 0).toDouble(),
              color: colors[e.key],
              title: '${byStatus[e.value]}',
              radius: 55,
              titleStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
            ))
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cases by Status', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(PieChartData(
                    sections: sections,
                    centerSpaceRadius: 40,
                    sectionsSpace: 3,
                  )),
                ),
                const SizedBox(width: 20),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: CaseStatus.values.asMap().entries
                      .where((e) => (byStatus[e.value] ?? 0) > 0)
                      .map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, decoration: BoxDecoration(color: colors[e.key], shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                Text(e.value.label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                                const SizedBox(width: 4),
                                Text('(${byStatus[e.value]})', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseTypeBreakdown(CasesProvider cp) {
    final byType = cp.casesByType;
    if (byType.isEmpty) return const SizedBox.shrink();

    final maxVal = byType.values.reduce((a, b) => a > b ? a : b);

    final typeColors = {
      CaseType.civil: const Color(0xFF8B5CF6),
      CaseType.criminal: const Color(0xFFEF4444),
      CaseType.family: const Color(0xFFEC4899),
      CaseType.property: const Color(0xFF10B981),
      CaseType.labour: const Color(0xFF3B82F6),
      CaseType.consumer: const Color(0xFFF59E0B),
      CaseType.constitutional: const Color(0xFF0D1B2A),
      CaseType.revenue: const Color(0xFF6366F1),
      CaseType.other: const Color(0xFF6B7280),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Case Types', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...byType.entries.map((e) {
            final ratio = e.value / maxVal;
            final color = typeColors[e.key]!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key.label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                      Text('${e.value}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: color.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildWinLossCard(CasesProvider cp) {
    final won = cp.cases.where((c) => c.status == CaseStatus.won).length;
    final lost = cp.cases.where((c) => c.status == CaseStatus.lost).length;
    if (won == 0 && lost == 0) return const SizedBox.shrink();

    final total = won + lost;
    final winRate = total > 0 ? ((won / total) * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.gradientNavy, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: AppColors.gold, size: 24),
              const SizedBox(width: 8),
              Text('Win/Loss Record', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _wlStat('$won', 'Won', AppColors.success)),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(child: _wlStat('$lost', 'Lost', AppColors.error)),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(child: _wlStat('$winRate%', 'Win Rate', AppColors.gold)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                if (won > 0)
                  Expanded(
                    flex: won,
                    child: Container(height: 12, color: AppColors.success),
                  ),
                if (lost > 0)
                  Expanded(
                    flex: lost,
                    child: Container(height: 12, color: AppColors.error),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _wlStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60)),
      ],
    );
  }

  Widget _buildOfficeInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.navy.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.business, color: AppColors.navy, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_firmName, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
                  Text('Advocates & Legal Consultants', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 12),
          _officeInfoRow(Icons.location_on_outlined, 'Office Address', _officeAddress),
          _officeInfoRow(Icons.account_balance_outlined, 'Practice Areas', _practiceAreas),
          _officeInfoRow(Icons.verified_outlined, 'Bar Enrollment', _enrollment),
        ],
      ),
    );
  }

  Widget _officeInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
