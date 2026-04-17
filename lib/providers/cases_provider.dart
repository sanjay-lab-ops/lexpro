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

  List<LegalCase> _getSampleCases() => [];
}
