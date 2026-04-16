import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/clients_provider.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';
import '../../widgets/common_widgets.dart';
import '../cases/case_detail_screen.dart';

class ClientDetailScreen extends StatelessWidget {
  final String clientId;

  const ClientDetailScreen({super.key, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ClientsProvider, CasesProvider>(
      builder: (_, clientProv, caseProv, __) {
        final client = clientProv.getClientById(clientId);
        if (client == null) return const Scaffold(body: Center(child: Text('Client not found')));

        final cases = caseProv.getCasesForClient(clientId);
        final initials = client.name.split(' ').take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.navyDark,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: AppColors.gradientNavy, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(initials, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(client.name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                          Text(
                            client.type.name[0].toUpperCase() + client.type.name.substring(1),
                            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.goldLight),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Client since ${DateFormat('MMM yyyy').format(client.addedDate)}',
                            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54),
                          ),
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
                      // Quick contacts
                      Row(
                        children: [
                          Expanded(
                            child: _actionButton(
                              icon: Icons.phone_outlined,
                              label: 'Call',
                              color: AppColors.success,
                              onTap: () => _copyToClipboard(context, client.phone),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (client.email != null)
                            Expanded(
                              child: _actionButton(
                                icon: Icons.email_outlined,
                                label: 'Email',
                                color: AppColors.info,
                                onTap: () => _copyToClipboard(context, client.email!),
                              ),
                            ),
                          if (client.email != null) const SizedBox(width: 10),
                          Expanded(
                            child: _actionButton(
                              icon: Icons.message_outlined,
                              label: 'WhatsApp',
                              color: const Color(0xFF25D366),
                              onTap: () {},
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),

                      const SizedBox(height: 20),

                      // Contact Details
                      _infoCard('Contact Details', [
                        _infoRow('Phone', client.phone, Icons.phone_outlined, copyable: true, onCopy: () => _copyToClipboard(context, client.phone)),
                        if (client.email != null) _infoRow('Email', client.email!, Icons.email_outlined, copyable: true, onCopy: () => _copyToClipboard(context, client.email!)),
                        if (client.address != null) _infoRow('Address', client.address!, Icons.location_on_outlined),
                      ]).animate().fadeIn(delay: 100.ms),

                      if (client.aadharNumber != null || client.panNumber != null) ...[
                        const SizedBox(height: 12),
                        _infoCard('KYC Documents', [
                          if (client.aadharNumber != null) _infoRow('Aadhar', client.aadharNumber!, Icons.credit_card),
                          if (client.panNumber != null) _infoRow('PAN', client.panNumber!, Icons.badge_outlined),
                        ]).animate().fadeIn(delay: 150.ms),
                      ],

                      if (client.notes != null && client.notes!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _infoCard('Notes', [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(client.notes!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary, height: 1.6)),
                          ),
                        ]).animate().fadeIn(delay: 200.ms),
                      ],

                      const SizedBox(height: 20),

                      // Cases
                      SectionHeader(
                        title: 'Cases (${cases.length})',
                        action: cases.isNotEmpty ? 'Add Case' : null,
                        onAction: () {},
                      ),
                      const SizedBox(height: 12),

                      if (cases.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.gavel, color: AppColors.textSecondary, size: 20),
                              const SizedBox(width: 8),
                              Text('No cases for this client', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                            ],
                          ),
                        )
                      else
                        ...cases.asMap().entries.map((e) => _buildCaseTile(context, e.value, e.key)),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _actionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.poppins(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon, {bool copyable = false, VoidCallback? onCopy}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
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
          if (copyable)
            InkWell(
              onTap: onCopy,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.copy_outlined, size: 16, color: AppColors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCaseTile(BuildContext context, LegalCase c, int index) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: c.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.navy.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.gavel, size: 20, color: AppColors.navy),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.caseNumber, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                  Text(c.title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(c.court, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge(status: c.status),
                const SizedBox(height: 4),
                CaseTypeBadge(caseType: c.caseType),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 60).ms);
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied to clipboard', style: GoogleFonts.poppins()), duration: const Duration(seconds: 2)),
    );
  }
}
