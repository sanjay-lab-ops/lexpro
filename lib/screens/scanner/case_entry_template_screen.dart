import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class CaseEntryTemplateScreen extends StatelessWidget {
  const CaseEntryTemplateScreen({super.key});

  static const _template = '''
══════════════════════════════════════
       LEXPRO CASE ENTRY FORM
   Your Law Firm, Karnataka
══════════════════════════════════════

CASE DETAILS
────────────
Case Number      :
Case Title       :
Case Type        : [ ] Civil  [ ] Criminal  [ ] Family
                   [ ] Property  [ ] Labour  [ ] Consumer
                   [ ] Revenue  [ ] Constitutional
Client Name      :
Client Phone     :
Client Address   :
Aadhar No.       :
PAN No.          :

COURT DETAILS
─────────────
Court Name       :
Court Room       :
Judge Name       :
Filing Date      : DD/MM/YYYY
Next Hearing     : DD/MM/YYYY
Hearing Purpose  :

OPPOSING PARTY
──────────────
Name             :
Advocate Name    :

CASE STATUS
───────────
Status           : [ ] Active  [ ] Adjourned  [ ] Disposed
                   [ ] Won  [ ] Lost
Is Urgent        : [ ] Yes  [ ] No

DOCUMENTS NEEDED
────────────────
[ ] Sale Deed / Agreement
[ ] RTC Extract (Pahani)
[ ] Mutation Certificate (Khata)
[ ] EC (Encumbrance Certificate)
[ ] Aadhar / PAN of Client
[ ] Court Summons / Notice
[ ] Previous Orders
[ ] Vakalatnama
[ ] Power of Attorney
[ ] Other: ________________

TASKS TO DO
───────────
1.
2.
3.

BRIEF FACTS
───────────
(Write 3-4 lines about the case)




══════════════════════════════════════
   Fill & Give to Office to Enter
══════════════════════════════════════
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Case Entry Template'),
        backgroundColor: AppColors.navyDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all),
            tooltip: 'Copy template',
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: _template));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Template copied — paste in WhatsApp or Notes'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyDark, AppColors.navyLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description, color: AppColors.gold, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Case Entry Format', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text('Print or WhatsApp this to your clerk/client', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // How to use
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Text('How to use', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold)),
                  ]),
                  const SizedBox(height: 8),
                  _step('1', 'Copy this template (tap copy icon above)'),
                  _step('2', 'Send via WhatsApp or print for your clerk'),
                  _step('3', 'Clerk fills details from the physical file'),
                  _step('4', 'Give back to you → you enter in Add Case screen'),
                  _step('5', 'Or scan the filled form using Document Scanner'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Template display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: SelectableText(
                _template,
                style: GoogleFonts.sourceCodePro(
                  fontSize: 11.5,
                  color: AppColors.textPrimary,
                  height: 1.6,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Karnataka-specific docs guide
            _docsGuide(),
          ],
        ),
      ),
    );
  }

  Widget _step(String num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20, height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            child: Text(num, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  Widget _docsGuide() {
    final guides = [
      ('Property / Land Case', ['RTC Extract (Pahani)', 'Mutation Certificate (Khata)', 'EC from Sub-Registrar', 'Sale Deed / Gift Deed', 'Sketch / Survey Map', 'Tax Paid Receipts']),
      ('Divorce / Family Case', ['Marriage Certificate', 'Aadhar of Both Parties', 'Children Birth Certificate', 'Income Proof of Both', 'Bank Statements', 'Medical Reports (if any)']),
      ('Criminal Case', ['FIR Copy', 'Charge Sheet', 'Bail Order (if obtained)', 'Witness List', 'Medical Report', 'CCTV / Evidence']),
      ('Consumer Case', ['Bill / Invoice', 'Warranty Card', 'Complaint Letters Sent', 'Company Reply', 'Photos of Defect', 'Expert Report']),
      ('Labour Case', ['Appointment Letter', 'Termination Letter', 'Salary Slips (6 months)', 'Form 16 / IT Returns', 'ESI / PF Records', 'Service Certificate']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Documents Needed — By Case Type', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        ...guides.map((g) => _docTypeCard(g.$1, g.$2)),
      ],
    );
  }

  Widget _docTypeCard(String type, List<String> docs) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(type, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 8),
          ...docs.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const Icon(Icons.check_circle_outline, size: 14, color: AppColors.success),
              const SizedBox(width: 6),
              Text(d, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary)),
            ]),
          )),
        ],
      ),
    );
  }
}
