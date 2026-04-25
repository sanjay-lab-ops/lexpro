import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/ocr_service.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';

class DocumentScannerScreen extends StatefulWidget {
  final String? linkedCaseId;
  final String? linkedDocumentId;

  const DocumentScannerScreen({super.key, this.linkedCaseId, this.linkedDocumentId});

  @override
  State<DocumentScannerScreen> createState() => _DocumentScannerScreenState();
}

class _DocumentScannerScreenState extends State<DocumentScannerScreen> {
  final _ocr = OcrService();
  final _picker = ImagePicker();

  File? _image;
  bool _scanning = false;
  String? _rawText;
  ExtractedCaseInfo? _extracted;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _scanning = true;
      _rawText = null;
      _extracted = null;
    });

    try {
      final text = await _ocr.scanImage(_image!);
      final info = _ocr.extractCaseInfo(text);
      setState(() {
        _rawText = text;
        _extracted = info;
        _scanning = false;
      });
    } catch (e) {
      setState(() => _scanning = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Document Scanner'),
        backgroundColor: AppColors.navyDark,
        actions: [
          if (_rawText != null)
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copy text',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _rawText!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Text copied to clipboard')),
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
            // Scan buttons
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.camera_alt,
                    label: 'Take Photo',
                    color: AppColors.navy,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.photo_library,
                    label: 'From Gallery',
                    color: AppColors.navyLight,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Image preview
            if (_image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, width: double.infinity, height: 200, fit: BoxFit.cover),
              ),

            const SizedBox(height: 16),

            // Scanning indicator
            if (_scanning)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold)),
                    const SizedBox(width: 12),
                    Text('Reading document…', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),

            // Extracted info
            if (_extracted != null) ...[
              _SectionCard(
                title: 'Extracted Information',
                icon: Icons.auto_awesome,
                color: AppColors.gold,
                child: Column(
                  children: [
                    if (_extracted!.caseNumber != null)
                      _InfoRow(label: 'Case Number', value: _extracted!.caseNumber!),
                    if (_extracted!.courtName != null)
                      _InfoRow(label: 'Court', value: _extracted!.courtName!),
                    if (_extracted!.clientName != null)
                      _InfoRow(label: 'Party Name', value: _extracted!.clientName!),
                    if (_extracted!.judgeName != null)
                      _InfoRow(label: 'Judge', value: _extracted!.judgeName!),
                    if (_extracted!.orderDate != null)
                      _InfoRow(label: 'Order Date', value: DateFormat('dd MMM yyyy').format(_extracted!.orderDate!)),
                    if (_extracted!.nextHearingDate != null)
                      _InfoRow(
                        label: 'Next Hearing',
                        value: DateFormat('dd MMM yyyy').format(_extracted!.nextHearingDate!),
                        highlight: true,
                      ),
                    if (_extracted!.detectedDates.isNotEmpty)
                      _InfoRow(label: 'All Dates Found', value: _extracted!.detectedDates.join(', ')),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Action buttons
              _buildActionButtons(),

              const SizedBox(height: 12),
            ],

            // Raw text
            if (_rawText != null && _rawText!.isNotEmpty)
              _SectionCard(
                title: 'Scanned Text',
                icon: Icons.article_outlined,
                color: AppColors.navy,
                child: Text(
                  _rawText!,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary, height: 1.5),
                ),
              ),

            // Empty state
            if (_image == null && !_scanning)
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.navy.withOpacity(0.06),
                borderRadius: BorderRadius.circular(45),
              ),
              child: const Icon(Icons.document_scanner, size: 44, color: AppColors.navy),
            ),
            const SizedBox(height: 20),
            Text(
              'Scan Any Legal Document',
              style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Take a photo or pick from gallery.\nThe app will read and extract:\n• Case number\n• Court name\n• Party names\n• Next hearing date\n• Order dates',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.8),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              'Works with: Court notices • Orders • Plaints\nSummons • Bail orders • Vakalatnamas',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary.withOpacity(0.7), fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<CasesProvider>(
      builder: (_, cp, __) {
        final cases = cp.cases;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Link to Case', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            // Auto-match case
            if (_extracted?.caseNumber != null) ...[
              Builder(builder: (_) {
                final matched = cases.where((c) =>
                    c.caseNumber.toLowerCase().contains(_extracted!.caseNumber!.toLowerCase()) ||
                    _extracted!.caseNumber!.toLowerCase().contains(c.caseNumber.toLowerCase())).toList();
                if (matched.isNotEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.success.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome, size: 16, color: AppColors.success),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Auto-matched: ${matched.first.title}',
                                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _linkToCase(matched.first, cp),
                              child: Text('Link', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }
                return const SizedBox();
              }),
            ],
            ElevatedButton.icon(
              onPressed: () => _showCaseSelector(cases, cp),
              icon: const Icon(Icons.link, size: 16),
              label: Text('Choose Case to Link', style: GoogleFonts.poppins(fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _linkToCase(LegalCase c, CasesProvider cp) {
    if (_extracted?.nextHearingDate != null || _extracted?.judgeName != null) {
      final updated = LegalCase(
        id: c.id,
        caseNumber: c.caseNumber,
        title: c.title,
        clientId: c.clientId,
        clientName: c.clientName,
        caseType: c.caseType,
        status: c.status,
        court: c.court,
        courtRoom: c.courtRoom,
        opposingParty: c.opposingParty,
        opposingAdvocate: c.opposingAdvocate,
        filingDate: c.filingDate,
        nextHearingDate: _extracted!.nextHearingDate ?? c.nextHearingDate,
        judge: _extracted!.judgeName ?? c.judge,
        description: c.description,
        documents: c.documents,
        tasks: c.tasks,
        hearingHistory: c.hearingHistory,
        stageHistory: c.stageHistory,
        notes: c.notes,
        isUrgent: c.isUrgent,
      );
      cp.updateCase(updated);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Linked to ${c.title}${_extracted?.nextHearingDate != null ? " — hearing date updated" : ""}'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
  }

  void _showCaseSelector(List<LegalCase> cases, CasesProvider cp) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, sc) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Select Case', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: cases.length,
                itemBuilder: (_, i) {
                  final c = cases[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.navy.withOpacity(0.1),
                      child: Text(c.caseType.label[0], style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
                    ),
                    title: Text(c.title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${c.caseNumber} • ${c.clientName}', style: GoogleFonts.poppins(fontSize: 11)),
                    onTap: () {
                      Navigator.pop(context);
                      _linkToCase(c, cp);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 6),
            Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _SectionCard({required this.title, required this.icon, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const Divider(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: highlight ? AppColors.error : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
