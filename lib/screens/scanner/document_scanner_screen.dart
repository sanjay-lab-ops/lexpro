import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/ocr_service.dart';
import '../../providers/cases_provider.dart';
import '../../models/case_model.dart';

class DocumentScannerScreen extends StatefulWidget {
  final String? linkedCaseId;
  const DocumentScannerScreen({super.key, this.linkedCaseId});

  @override
  State<DocumentScannerScreen> createState() => _DocumentScannerScreenState();
}

class _DocumentScannerScreenState extends State<DocumentScannerScreen> {
  final _ocr = OcrService();
  final _picker = ImagePicker();

  File? _imageFile;
  bool _scanning = false;
  String? _rawText;
  ExtractedCaseInfo? _extracted;
  String? _sourceFileName;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  // ── Pick image from camera ──
  Future<void> _fromCamera() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (picked == null) return;
    _sourceFileName = 'Camera photo';
    await _processImage(File(picked.path));
  }

  // ── Pick image from gallery / file manager ──
  Future<void> _uploadFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: false,
      withReadStream: false,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    _sourceFileName = file.name;
    final path = file.path;
    if (path == null) return;

    final ext = file.extension?.toLowerCase() ?? '';
    if (ext == 'pdf') {
      await _processPdf(File(path));
    } else {
      await _processImage(File(path));
    }
  }

  // ── OCR on image ──
  Future<void> _processImage(File file) async {
    setState(() {
      _imageFile = file;
      _scanning = true;
      _rawText = null;
      _extracted = null;
    });
    try {
      final text = await _ocr.scanImage(file);
      _finishExtraction(text);
    } catch (e) {
      setState(() => _scanning = false);
      _showError('Could not read image: $e');
    }
  }

  // ── Extract text from PDF ──
  Future<void> _processPdf(File file) async {
    setState(() {
      _imageFile = null;
      _scanning = true;
      _rawText = null;
      _extracted = null;
    });
    try {
      final bytes = await file.readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      final extractor = PdfTextExtractor(document);
      final text = extractor.extractText();
      document.dispose();
      if (text.trim().isEmpty) {
        // Scanned PDF — no selectable text
        setState(() => _scanning = false);
        _showError(
          'This PDF is a scanned image.\nPlease take a photo of the document using the camera instead.',
        );
        return;
      }
      _finishExtraction(text);
    } catch (e) {
      setState(() => _scanning = false);
      _showError('Could not read PDF: $e');
    }
  }

  void _finishExtraction(String text) {
    final info = _ocr.extractCaseInfo(text);
    setState(() {
      _rawText = text;
      _extracted = info;
      _scanning = false;
    });
  }

  void _showError(String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Could not read', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins(color: AppColors.navy)),
          ),
        ],
      ),
    );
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
              tooltip: 'Copy extracted text',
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
            // ── Upload buttons ──
            _buildUploadSection(),
            const SizedBox(height: 16),

            // ── Source file name ──
            if (_sourceFileName != null && !_scanning)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(Icons.insert_drive_file, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _sourceFileName!,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // ── Image preview ──
            if (_imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_imageFile!, width: double.infinity, height: 180, fit: BoxFit.cover),
              ),

            // ── Scanning indicator ──
            if (_scanning)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.gold)),
                    const SizedBox(width: 14),
                    Text('Reading document…',
                        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),

            // ── Extracted info ──
            if (_extracted != null) ...[
              const SizedBox(height: 4),
              _ExtractedCard(extracted: _extracted!),
              const SizedBox(height: 12),
              _buildLinkSection(),
            ],

            // ── Raw text ──
            if (_rawText != null && _rawText!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _RawTextCard(text: _rawText!),
            ],

            // ── Empty state ──
            if (!_scanning && _extracted == null && _imageFile == null)
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      children: [
        // Primary: Upload File button
        GestureDetector(
          onTap: _uploadFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDark, AppColors.navyLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: AppColors.navy.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.upload_file, size: 36, color: AppColors.gold),
                const SizedBox(height: 8),
                Text('Upload Document',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('PDF, JPG, PNG from your phone',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54)),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Secondary: Camera
        GestureDetector(
          onTap: _fromCamera,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 20, color: AppColors.navy),
                const SizedBox(width: 8),
                Text('Take Photo of Document',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.navy)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLinkSection() {
    return Consumer<CasesProvider>(
      builder: (_, cp, __) {
        final cases = cp.cases;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Auto-match
            if (_extracted?.caseNumber != null) ...[
              Builder(builder: (_) {
                final matched = cases.where((c) =>
                    c.caseNumber.toLowerCase().contains(_extracted!.caseNumber!.toLowerCase()) ||
                    _extracted!.caseNumber!.toLowerCase().contains(c.caseNumber.toLowerCase())).toList();
                if (matched.isEmpty) return const SizedBox();
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, size: 16, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Matched case found',
                                style: GoogleFonts.poppins(fontSize: 11, color: AppColors.success)),
                            Text(matched.first.title,
                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _linkToCase(matched.first, cp),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          minimumSize: Size.zero,
                        ),
                        child: Text('Link', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                );
              }),
            ],

            OutlinedButton.icon(
              onPressed: () => _showCaseSelector(cases, cp),
              icon: const Icon(Icons.link, size: 16),
              label: Text('Link to a Case', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.navy),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 84, height: 84,
              decoration: BoxDecoration(color: AppColors.navy.withOpacity(0.07), shape: BoxShape.circle),
              child: const Icon(Icons.upload_file, size: 42, color: AppColors.navy),
            ),
            const SizedBox(height: 18),
            Text(
              'Upload Any Legal Document',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Supported formats',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            _formatChips(),
            const SizedBox(height: 16),
            Text(
              'App will automatically extract',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            _extractChips(),
          ],
        ),
      ),
    );
  }

  Widget _formatChips() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: ['PDF', 'JPG', 'PNG'].map((f) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.navy.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.navy.withOpacity(0.15)),
        ),
        child: Text(f, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy)),
      )).toList(),
    );
  }

  Widget _extractChips() {
    final items = ['Case Number', 'Court Name', 'Party Names', 'Hearing Date', 'Judge Name', 'Order Date'];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: items.map((i) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.gold.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
        ),
        child: Text(i, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.gold, fontWeight: FontWeight.w600)),
      )).toList(),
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
        content: Text(
          'Linked to ${c.title}'
          '${_extracted?.nextHearingDate != null ? " — hearing date updated" : ""}',
        ),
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
        initialChildSize: 0.6, maxChildSize: 0.9, minChildSize: 0.4, expand: false,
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
                      child: Text(c.caseType.label[0],
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
                    ),
                    title: Text(c.title,
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${c.caseNumber} • ${c.clientName}',
                        style: GoogleFonts.poppins(fontSize: 11)),
                    onTap: () { Navigator.pop(context); _linkToCase(c, cp); },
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

// ── Extracted info card ──
class _ExtractedCard extends StatelessWidget {
  final ExtractedCaseInfo extracted;
  const _ExtractedCard({required this.extracted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome, size: 16, color: AppColors.gold),
            const SizedBox(width: 6),
            Text('Extracted from Document',
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold)),
          ]),
          const Divider(height: 16),
          if (extracted.caseNumber != null) _row('Case No.', extracted.caseNumber!),
          if (extracted.courtName != null) _row('Court', extracted.courtName!),
          if (extracted.clientName != null) _row('Party', extracted.clientName!),
          if (extracted.judgeName != null) _row('Judge', extracted.judgeName!),
          if (extracted.orderDate != null)
            _row('Document Date', DateFormat('dd MMM yyyy').format(extracted.orderDate!)),
          if (extracted.nextHearingDate != null)
            _row('Next Hearing', DateFormat('dd MMM yyyy').format(extracted.nextHearingDate!),
                highlight: true),
          if (extracted.detectedDates.isNotEmpty && extracted.nextHearingDate == null)
            _row('Dates Found', extracted.detectedDates.take(4).join(' | ')),
          if (extracted.caseNumber == null && extracted.courtName == null &&
              extracted.nextHearingDate == null)
            Text(
              'Could not identify case details. Try a clearer photo or a typed (non-handwritten) document.',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110,
              child: Text(label,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary))),
          Expanded(
            child: Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlight ? AppColors.error : AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

// ── Raw text card ──
class _RawTextCard extends StatefulWidget {
  final String text;
  const _RawTextCard({required this.text});

  @override
  State<_RawTextCard> createState() => _RawTextCardState();
}

class _RawTextCardState extends State<_RawTextCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final preview = widget.text.length > 400 ? widget.text.substring(0, 400) + '…' : widget.text;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.article_outlined, size: 15, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text('Full Scanned Text',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'Show less' : 'Show all',
                  style: GoogleFonts.poppins(fontSize: 11, color: AppColors.navy,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
            _expanded ? widget.text : preview,
            style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textPrimary, height: 1.6),
          ),
        ],
      ),
    );
  }
}
