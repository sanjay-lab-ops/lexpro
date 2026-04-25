import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../theme/app_theme.dart';
import '../../providers/cases_provider.dart';
import '../../providers/clients_provider.dart';
import '../../models/case_model.dart';
import '../../models/client_model.dart';
import '../../services/ocr_service.dart';

class AddCaseScreen extends StatefulWidget {
  const AddCaseScreen({super.key});

  @override
  State<AddCaseScreen> createState() => _AddCaseScreenState();
}

class _AddCaseScreenState extends State<AddCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _caseNumberCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _courtCtrl = TextEditingController();
  final _judgeCtrl = TextEditingController();
  final _opposingPartyCtrl = TextEditingController();
  final _opposingAdvocateCtrl = TextEditingController();
  final _courtRoomCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  CaseType _caseType = CaseType.civil;
  CaseStatus _status = CaseStatus.active;
  DateTime _filingDate = DateTime.now();
  DateTime? _nextHearingDate;
  String? _selectedClientId;
  String? _selectedClientName;
  bool _isUrgent = false;
  bool _isSaving = false;
  bool _isScanning = false;
  final _ocr = OcrService();
  final _imagePicker = ImagePicker();

  @override
  void dispose() {
    _caseNumberCtrl.dispose();
    _titleCtrl.dispose();
    _courtCtrl.dispose();
    _judgeCtrl.dispose();
    _opposingPartyCtrl.dispose();
    _opposingAdvocateCtrl.dispose();
    _courtRoomCtrl.dispose();
    _descCtrl.dispose();
    _ocr.dispose();
    super.dispose();
  }

  // Karnataka courts list
  final List<String> _karnatakaCourtsList = [
    'Supreme Court of India',
    'High Court of Karnataka, Bengaluru',
    'High Court of Karnataka, Dharwad Bench',
    'High Court of Karnataka, Kalaburagi Bench',
    'City Civil Court, Bengaluru',
    'City Civil & Sessions Court, Bengaluru',
    'Principal City Civil Court, Bengaluru',
    'Family Court, Bengaluru',
    'Sessions Court, Bengaluru',
    'Fast Track Court, Bengaluru',
    'Labour Court, Bengaluru',
    'Consumer Forum, Bengaluru',
    'District Court, Mysuru',
    'District Court, Hubballi',
    'District Court, Mangaluru',
    'District Court, Belagavi',
    'District Court, Kalaburagi',
    'District Court, Davangere',
    'District Court, Shivamogga',
    'District Court, Tumakuru',
    'District Court, Vijayapura',
    'District Court, Ballari',
    'District Court, Hassan',
    'Revenue Court, Bengaluru',
    'Debt Recovery Tribunal, Bengaluru',
    'NCLT, Bengaluru',
    'CAT, Bengaluru',
    'ITAT, Bengaluru',
  ];

  // ── Scan document and auto-fill form ──
  Future<void> _scanToFill(ImageSource? source) async {
    String? text;

    try {
      if (source != null) {
        final picked = await _imagePicker.pickImage(source: source, imageQuality: 90);
        if (picked == null) return;
        setState(() => _isScanning = true);
        text = await _ocr.scanImage(File(picked.path));
      } else {
        // File picker for PDF / image
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        );
        if (result == null || result.files.isEmpty) return;
        final path = result.files.first.path;
        if (path == null) return;
        setState(() => _isScanning = true);
        final ext = result.files.first.extension?.toLowerCase() ?? '';
        if (ext == 'pdf') {
          final bytes = await File(path).readAsBytes();
          final doc = PdfDocument(inputBytes: bytes);
          text = PdfTextExtractor(doc).extractText();
          doc.dispose();
          if (text.trim().isEmpty) {
            setState(() => _isScanning = false);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Scanned PDF has no selectable text — use camera instead.'),
                backgroundColor: AppColors.warning,
              ));
            }
            return;
          }
        } else {
          text = await _ocr.scanImage(File(path));
        }
      }

      if (text == null || text.trim().isEmpty) {
        setState(() => _isScanning = false);
        return;
      }

      final info = _ocr.extractCaseInfo(text);
      _applyExtracted(info);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read document: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      setState(() => _isScanning = false);
    }
  }

  void _applyExtracted(ExtractedCaseInfo info) {
    setState(() {
      if (info.caseNumber != null && _caseNumberCtrl.text.isEmpty) {
        _caseNumberCtrl.text = info.caseNumber!;
      }
      if (info.courtName != null && _courtCtrl.text.isEmpty) {
        _courtCtrl.text = info.courtName!;
      }
      if (info.judgeName != null && _judgeCtrl.text.isEmpty) {
        _judgeCtrl.text = info.judgeName!;
      }
      if (info.clientName != null && _titleCtrl.text.isEmpty) {
        _titleCtrl.text = info.clientName!;
      }
      if (info.nextHearingDate != null) {
        _nextHearingDate = info.nextHearingDate;
      }
      if (info.orderDate != null && info.orderDate!.isBefore(DateTime.now())) {
        _filingDate = info.orderDate!;
      }
    });

    // Show summary snackbar
    final filled = <String>[];
    if (info.caseNumber != null) filled.add('Case No.');
    if (info.courtName != null) filled.add('Court');
    if (info.judgeName != null) filled.add('Judge');
    if (info.nextHearingDate != null) filled.add('Hearing date');
    if (info.clientName != null) filled.add('Title');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          filled.isEmpty
              ? 'Could not extract details — fill manually.'
              : 'Auto-filled: ${filled.join(', ')}',
        ),
        backgroundColor: filled.isEmpty ? AppColors.warning : AppColors.success,
        duration: const Duration(seconds: 3),
      ));
    }
  }

  void _showScanOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 8,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            Text('Scan Document to Fill Form',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
            Text('App will auto-fill case number, court, judge, hearing date',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            _scanOption(Icons.camera_alt, 'Take Photo', 'Point camera at the document', AppColors.navy, () {
              Navigator.pop(context);
              _scanToFill(ImageSource.camera);
            }),
            const SizedBox(height: 10),
            _scanOption(Icons.upload_file, 'Upload File', 'Pick PDF or image from phone', AppColors.gold, () {
              Navigator.pop(context);
              _scanToFill(null);
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _scanOption(IconData icon, String title, String sub, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color == AppColors.gold ? AppColors.navyDark : Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text(sub, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('New Case'),
        backgroundColor: AppColors.navyDark,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveCase,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                color: AppColors.gold,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Scan to Fill banner ──
            GestureDetector(
              onTap: _isScanning ? null : _showScanOptions,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navyDark, Color(0xFF1B3A5C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.navy.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: _isScanning
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold)),
                          const SizedBox(width: 12),
                          Text('Reading document…', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white)),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.document_scanner, color: AppColors.gold, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Scan to Fill',
                                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                                Text('Take photo or upload PDF — auto-fills the form',
                                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.white54)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.gold),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 12),

            // Urgent Toggle
            _buildSection(
              child: Row(
                children: [
                  const Icon(Icons.priority_high, color: AppColors.error, size: 22),
                  const SizedBox(width: 10),
                  Text('Mark as Urgent', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Switch(
                    value: _isUrgent,
                    onChanged: (v) => setState(() => _isUrgent = v),
                    activeColor: AppColors.error,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Basic Information',
              child: Column(
                children: [
                  _buildField(
                    controller: _caseNumberCtrl,
                    label: 'Case Number *',
                    hint: 'e.g. OS/234/2024',
                    icon: Icons.tag,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _titleCtrl,
                    label: 'Case Title *',
                    hint: 'e.g. Ramesh vs State of Karnataka',
                    icon: Icons.title,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  // Case Type
                  DropdownButtonFormField<CaseType>(
                    value: _caseType,
                    decoration: InputDecoration(
                      labelText: 'Case Type *',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: CaseType.values.map((t) => DropdownMenuItem(
                      value: t,
                      child: Text(t.label, style: GoogleFonts.poppins(fontSize: 14)),
                    )).toList(),
                    onChanged: (v) => setState(() => _caseType = v!),
                  ),
                  const SizedBox(height: 12),
                  // Status
                  DropdownButtonFormField<CaseStatus>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: 'Status *',
                      prefixIcon: const Icon(Icons.info_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: CaseStatus.values.map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.label, style: GoogleFonts.poppins(fontSize: 14)),
                    )).toList(),
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Client',
              child: Consumer<ClientsProvider>(
                builder: (_, cp, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedClientId,
                      decoration: InputDecoration(
                        labelText: 'Select Client *',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: [
                        ...cp.clients.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name, style: GoogleFonts.poppins(fontSize: 14)),
                        )),
                      ],
                      onChanged: (v) {
                        setState(() {
                          _selectedClientId = v;
                          _selectedClientName = cp.clients.firstWhere((c) => c.id == v).name;
                        });
                      },
                      validator: (v) => v == null ? 'Please select a client' : null,
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _quickAddClient(context, cp),
                      icon: const Icon(Icons.person_add_outlined, size: 16),
                      label: Text('Add New Client', style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Court Details',
              child: Column(
                children: [
                  // Court with autocomplete
                  Autocomplete<String>(
                    optionsBuilder: (v) => _karnatakaCourtsList
                        .where((c) => c.toLowerCase().contains(v.text.toLowerCase()))
                        .take(6),
                    onSelected: (v) => _courtCtrl.text = v,
                    fieldViewBuilder: (_, ctrl, fn, onSubmit) => TextFormField(
                      controller: ctrl,
                      focusNode: fn,
                      onFieldSubmitted: (_) => onSubmit(),
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Court Name *',
                        hintText: 'Search or type court name',
                        prefixIcon: const Icon(Icons.account_balance_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                      onChanged: (v) => _courtCtrl.text = v,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _judgeCtrl,
                    label: 'Judge / Bench',
                    hint: 'e.g. Hon. Justice M. Srinivas',
                    icon: Icons.gavel,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _courtRoomCtrl,
                    label: 'Court Hall / Room No.',
                    hint: 'e.g. Court Hall No. 5',
                    icon: Icons.door_back_door_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Opposing Party',
              child: Column(
                children: [
                  _buildField(
                    controller: _opposingPartyCtrl,
                    label: 'Opposing Party Name',
                    hint: 'e.g. State of Karnataka',
                    icon: Icons.people_outline,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _opposingAdvocateCtrl,
                    label: 'Opposing Advocate',
                    hint: 'e.g. Adv. Sharma',
                    icon: Icons.gavel,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Dates',
              child: Column(
                children: [
                  _datePicker(
                    label: 'Filing Date *',
                    date: _filingDate,
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _filingDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (d != null) setState(() => _filingDate = d);
                    },
                  ),
                  const SizedBox(height: 12),
                  _datePicker(
                    label: 'Next Hearing Date',
                    date: _nextHearingDate,
                    hint: 'Tap to set',
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _nextHearingDate ?? DateTime.now().add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                      );
                      if (d != null) setState(() => _nextHearingDate = d);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            _buildSection(
              title: 'Description & Notes',
              child: Column(
                children: [
                  _buildField(
                    controller: _descCtrl,
                    label: 'Case Description',
                    hint: 'Brief description of the case...',
                    icon: Icons.description_outlined,
                    maxLines: 4,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _isSaving ? null : _saveCase,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : Text('Save Case', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({String? title, required Widget child}) {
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
          if (title != null) ...[
            Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        alignLabelWithHint: maxLines > 1,
      ),
      validator: validator,
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime? date,
    String? hint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.background,
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                  Text(
                    date != null ? DateFormat('dd MMMM yyyy').format(date) : (hint ?? 'Select date'),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: date != null ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _quickAddClient(BuildContext context, ClientsProvider cp) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Quick Add Client', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *')),
            const SizedBox(height: 10),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *'), keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty && phoneCtrl.text.trim().isNotEmpty) {
                final client = Client(
                  id: cp.generateId(),
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  addedDate: DateTime.now(),
                );
                cp.addClient(client);
                setState(() {
                  _selectedClientId = client.id;
                  _selectedClientName = client.name;
                });
                Navigator.pop(context);
              }
            },
            child: Text('Add', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCase() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a client', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final cp = context.read<CasesProvider>();
    final newCase = LegalCase(
      id: cp.generateId(),
      caseNumber: _caseNumberCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      clientId: _selectedClientId!,
      clientName: _selectedClientName!,
      caseType: _caseType,
      status: _status,
      court: _courtCtrl.text.trim(),
      judge: _judgeCtrl.text.trim().isNotEmpty ? _judgeCtrl.text.trim() : null,
      opposingParty: _opposingPartyCtrl.text.trim().isNotEmpty ? _opposingPartyCtrl.text.trim() : null,
      opposingAdvocate: _opposingAdvocateCtrl.text.trim().isNotEmpty ? _opposingAdvocateCtrl.text.trim() : null,
      courtRoom: _courtRoomCtrl.text.trim().isNotEmpty ? _courtRoomCtrl.text.trim() : null,
      filingDate: _filingDate,
      nextHearingDate: _nextHearingDate,
      description: _descCtrl.text.trim(),
      isUrgent: _isUrgent,
      documents: [],
      tasks: [],
      hearingHistory: [],
    );

    await cp.addCase(newCase);
    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Case added successfully!', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
