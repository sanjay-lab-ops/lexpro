import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/case_model.dart';

class CasesProvider with ChangeNotifier {
  List<LegalCase> _cases = [];
  final _uuid = const Uuid();

  List<LegalCase> get cases => _cases;

  List<LegalCase> get activeCases => _cases.where((c) =>
    c.status == CaseStatus.active || c.status == CaseStatus.hearing).toList();

  List<LegalCase> get urgentCases => _cases.where((c) => c.isUrgent).toList();

  List<LegalCase> get upcomingHearings {
    final now = DateTime.now();
    final upcoming = _cases.where((c) =>
      c.nextHearingDate != null &&
      c.nextHearingDate!.isAfter(now) &&
      c.nextHearingDate!.isBefore(now.add(const Duration(days: 30)))
    ).toList();
    upcoming.sort((a, b) => a.nextHearingDate!.compareTo(b.nextHearingDate!));
    return upcoming;
  }

  List<LegalCase> get todayHearings {
    final now = DateTime.now();
    return _cases.where((c) =>
      c.nextHearingDate != null &&
      c.nextHearingDate!.year == now.year &&
      c.nextHearingDate!.month == now.month &&
      c.nextHearingDate!.day == now.day
    ).toList();
  }

  Map<CaseStatus, int> get casesByStatus {
    Map<CaseStatus, int> result = {};
    for (var status in CaseStatus.values) {
      result[status] = _cases.where((c) => c.status == status).length;
    }
    return result;
  }

  Map<CaseType, int> get casesByType {
    Map<CaseType, int> result = {};
    for (var type in CaseType.values) {
      final count = _cases.where((c) => c.caseType == type).length;
      if (count > 0) result[type] = count;
    }
    return result;
  }

  Future<void> loadCases() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('cases');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _cases = decoded.map((e) => LegalCase.fromJson(e)).toList();
    } else {
      _cases = _getSampleCases();
      await saveCases();
    }
    notifyListeners();
  }

  Future<void> saveCases() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cases', jsonEncode(_cases.map((c) => c.toJson()).toList()));
  }

  Future<void> addCase(LegalCase legalCase) async {
    _cases.add(legalCase);
    await saveCases();
    notifyListeners();
  }

  Future<void> updateCase(LegalCase updatedCase) async {
    final idx = _cases.indexWhere((c) => c.id == updatedCase.id);
    if (idx >= 0) {
      _cases[idx] = updatedCase;
      await saveCases();
      notifyListeners();
    }
  }

  Future<void> deleteCase(String id) async {
    _cases.removeWhere((c) => c.id == id);
    await saveCases();
    notifyListeners();
  }

  LegalCase? getCaseById(String id) {
    try {
      return _cases.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<LegalCase> getCasesForClient(String clientId) {
    return _cases.where((c) => c.clientId == clientId).toList();
  }

  List<LegalCase> getCasesForDate(DateTime date) {
    return _cases.where((c) =>
      c.nextHearingDate != null &&
      c.nextHearingDate!.year == date.year &&
      c.nextHearingDate!.month == date.month &&
      c.nextHearingDate!.day == date.day
    ).toList();
  }

  String generateId() => _uuid.v4();

  List<LegalCase> _getSampleCases() {
    final now = DateTime.now();
    return [
      LegalCase(
        id: _uuid.v4(),
        caseNumber: 'OS/234/2024',
        title: 'Ramesh vs State of Karnataka - Property Dispute',
        clientId: 'client-1',
        clientName: 'Ramesh Kumar',
        caseType: CaseType.property,
        status: CaseStatus.active,
        court: 'City Civil Court, Bengaluru',
        judge: 'Hon. Justice M. Srinivas',
        opposingParty: 'State of Karnataka',
        filingDate: now.subtract(const Duration(days: 120)),
        nextHearingDate: now.add(const Duration(days: 3)),
        courtRoom: 'Court Hall No. 5',
        description: 'Property dispute regarding 2 acres of agricultural land in Mysuru district.',
        isUrgent: true,
        documents: [
          CaseDocument(id: _uuid.v4(), name: 'Sale Deed', description: 'Original sale deed of the property', isObtained: true),
          CaseDocument(id: _uuid.v4(), name: 'Revenue Records (RTC)', description: 'Extract from Karnataka Land Records', isObtained: true, isFiled: true),
          CaseDocument(id: _uuid.v4(), name: 'Mutation Certificate', description: 'Property mutation certificate', isObtained: false),
        ],
        tasks: [
          CaseTask(id: _uuid.v4(), title: 'File Written Statement', priority: TaskPriority.urgent, dueDate: now.add(const Duration(days: 2))),
          CaseTask(id: _uuid.v4(), title: 'Collect RTC Extract', priority: TaskPriority.high, status: TaskStatus.completed),
        ],
      ),
      LegalCase(
        id: _uuid.v4(),
        caseNumber: 'CC/567/2024',
        title: 'Suresh vs Priya - Matrimonial Case',
        clientId: 'client-2',
        clientName: 'Suresh Reddy',
        caseType: CaseType.family,
        status: CaseStatus.hearing,
        court: 'Family Court, Bengaluru',
        judge: 'Hon. Judge Lalitha Devi',
        filingDate: now.subtract(const Duration(days: 200)),
        nextHearingDate: now.add(const Duration(days: 7)),
        description: 'Divorce petition with child custody proceedings.',
        documents: [
          CaseDocument(id: _uuid.v4(), name: 'Marriage Certificate', description: 'Original marriage certificate', isObtained: true, isFiled: true),
          CaseDocument(id: _uuid.v4(), name: 'Birth Certificate of Child', description: 'Child\'s birth certificate', isObtained: true),
          CaseDocument(id: _uuid.v4(), name: 'Income Proof', description: 'Salary slips for last 6 months', isObtained: false),
        ],
        tasks: [
          CaseTask(id: _uuid.v4(), title: 'Prepare cross examination questions', priority: TaskPriority.high, dueDate: now.add(const Duration(days: 5))),
        ],
      ),
      LegalCase(
        id: _uuid.v4(),
        caseNumber: 'CR/891/2024',
        title: 'State vs Mahesh - IPC 420 Cheating Case',
        clientId: 'client-3',
        clientName: 'Mahesh Gowda',
        caseType: CaseType.criminal,
        status: CaseStatus.active,
        court: 'Sessions Court, Bengaluru',
        judge: 'Hon. Sessions Judge P. Kumar',
        opposingParty: 'State of Karnataka',
        filingDate: now.subtract(const Duration(days: 60)),
        nextHearingDate: now.add(const Duration(days: 14)),
        description: 'Defense in cheating case under IPC Section 420.',
        documents: [
          CaseDocument(id: _uuid.v4(), name: 'FIR Copy', description: 'First Information Report', isObtained: true, isFiled: true),
          CaseDocument(id: _uuid.v4(), name: 'Charge Sheet', description: 'Police charge sheet', isObtained: true),
          CaseDocument(id: _uuid.v4(), name: 'Bank Statements', description: 'Account statements for evidence', isObtained: false),
        ],
        tasks: [
          CaseTask(id: _uuid.v4(), title: 'Study charge sheet thoroughly', priority: TaskPriority.medium, status: TaskStatus.inProgress),
          CaseTask(id: _uuid.v4(), title: 'Arrange bail documents', priority: TaskPriority.high, dueDate: now.add(const Duration(days: 10))),
        ],
      ),
    ];
  }
}
