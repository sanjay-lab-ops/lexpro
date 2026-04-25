import 'package:flutter/material.dart';

enum CaseStatus { active, hearing, adjourned, disposed, won, lost }
enum CaseType { civil, criminal, family, property, labour, consumer, constitutional, revenue, other }
enum TaskPriority { low, medium, high, urgent }
enum TaskStatus { pending, inProgress, completed }

// ── Case Stage (universal for all Indian court proceedings) ──
enum CaseStage {
  filing,
  registered,
  notice,
  appearance,
  writtenStatement,
  issuesFramed,
  evidence,
  arguments,
  reserved,
  decided,
}

extension CaseStageExtension on CaseStage {
  String get label {
    switch (this) {
      case CaseStage.filing:           return 'Case Filed';
      case CaseStage.registered:       return 'Case Registered';
      case CaseStage.notice:           return 'Notice / Summons Issued';
      case CaseStage.appearance:       return 'Parties Appeared';
      case CaseStage.writtenStatement: return 'Written Statement Filed';
      case CaseStage.issuesFramed:     return 'Issues / Charges Framed';
      case CaseStage.evidence:         return 'Evidence Recording';
      case CaseStage.arguments:        return 'Final Arguments';
      case CaseStage.reserved:         return 'Judgment Reserved';
      case CaseStage.decided:          return 'Case Decided';
    }
  }

  String get shortLabel {
    switch (this) {
      case CaseStage.filing:           return 'Filed';
      case CaseStage.registered:       return 'Registered';
      case CaseStage.notice:           return 'Notice';
      case CaseStage.appearance:       return 'Appearance';
      case CaseStage.writtenStatement: return 'WS Filed';
      case CaseStage.issuesFramed:     return 'Issues';
      case CaseStage.evidence:         return 'Evidence';
      case CaseStage.arguments:        return 'Arguments';
      case CaseStage.reserved:         return 'Reserved';
      case CaseStage.decided:          return 'Decided';
    }
  }

  /// Expected days to stay in this stage (Indian court realistic average)
  int get expectedDays {
    switch (this) {
      case CaseStage.filing:           return 7;
      case CaseStage.registered:       return 30;
      case CaseStage.notice:           return 90;
      case CaseStage.appearance:       return 90;
      case CaseStage.writtenStatement: return 90;
      case CaseStage.issuesFramed:     return 60;
      case CaseStage.evidence:         return 365;
      case CaseStage.arguments:        return 180;
      case CaseStage.reserved:         return 60;
      case CaseStage.decided:          return 0;
    }
  }

  IconData get icon {
    switch (this) {
      case CaseStage.filing:           return Icons.upload_file;
      case CaseStage.registered:       return Icons.assignment_turned_in;
      case CaseStage.notice:           return Icons.mail_outline;
      case CaseStage.appearance:       return Icons.person_outline;
      case CaseStage.writtenStatement: return Icons.edit_note;
      case CaseStage.issuesFramed:     return Icons.balance;
      case CaseStage.evidence:         return Icons.search;
      case CaseStage.arguments:        return Icons.record_voice_over;
      case CaseStage.reserved:         return Icons.hourglass_top;
      case CaseStage.decided:          return Icons.gavel;
    }
  }
}

class StageEntry {
  final CaseStage stage;
  final DateTime enteredOn;
  String notes;

  StageEntry({
    required this.stage,
    required this.enteredOn,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'stage': stage.index,
    'enteredOn': enteredOn.toIso8601String(),
    'notes': notes,
  };

  factory StageEntry.fromJson(Map<String, dynamic> json) => StageEntry(
    stage: CaseStage.values[json['stage'] ?? 0],
    enteredOn: DateTime.parse(json['enteredOn']),
    notes: json['notes'] ?? '',
  );
}

extension CaseStatusExtension on CaseStatus {
  String get label {
    switch (this) {
      case CaseStatus.active: return 'Active';
      case CaseStatus.hearing: return 'In Hearing';
      case CaseStatus.adjourned: return 'Adjourned';
      case CaseStatus.disposed: return 'Disposed';
      case CaseStatus.won: return 'Won';
      case CaseStatus.lost: return 'Lost';
    }
  }

  String get color {
    switch (this) {
      case CaseStatus.active: return '#3B82F6';
      case CaseStatus.hearing: return '#F59E0B';
      case CaseStatus.adjourned: return '#6B7280';
      case CaseStatus.disposed: return '#10B981';
      case CaseStatus.won: return '#10B981';
      case CaseStatus.lost: return '#EF4444';
    }
  }
}

extension CaseTypeExtension on CaseType {
  String get label {
    switch (this) {
      case CaseType.civil: return 'Civil';
      case CaseType.criminal: return 'Criminal';
      case CaseType.family: return 'Family';
      case CaseType.property: return 'Property';
      case CaseType.labour: return 'Labour';
      case CaseType.consumer: return 'Consumer';
      case CaseType.constitutional: return 'Constitutional';
      case CaseType.revenue: return 'Revenue';
      case CaseType.other: return 'Other';
    }
  }
}

class CaseDocument {
  final String id;
  final String name;
  final String description;
  bool isObtained;
  bool isFiled;
  final String? notes;
  String? imagePath;
  String? scannedText;
  DateTime? scannedAt;

  CaseDocument({
    required this.id,
    required this.name,
    required this.description,
    this.isObtained = false,
    this.isFiled = false,
    this.notes,
    this.imagePath,
    this.scannedText,
    this.scannedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'isObtained': isObtained,
    'isFiled': isFiled,
    'notes': notes,
    'imagePath': imagePath,
    'scannedText': scannedText,
    'scannedAt': scannedAt?.toIso8601String(),
  };

  factory CaseDocument.fromJson(Map<String, dynamic> json) => CaseDocument(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    isObtained: json['isObtained'] ?? false,
    isFiled: json['isFiled'] ?? false,
    notes: json['notes'],
    imagePath: json['imagePath'],
    scannedText: json['scannedText'],
    scannedAt: json['scannedAt'] != null ? DateTime.parse(json['scannedAt']) : null,
  );
}

class CaseTask {
  final String id;
  String title;
  String description;
  TaskPriority priority;
  TaskStatus status;
  DateTime? dueDate;

  CaseTask({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.dueDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'priority': priority.index,
    'status': status.index,
    'dueDate': dueDate?.toIso8601String(),
  };

  factory CaseTask.fromJson(Map<String, dynamic> json) => CaseTask(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    priority: TaskPriority.values[json['priority'] ?? 1],
    status: TaskStatus.values[json['status'] ?? 0],
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
  );
}

class HearingEntry {
  final String id;
  final DateTime date;
  final String purpose;
  String notes;
  String? orderPassed;

  HearingEntry({
    required this.id,
    required this.date,
    required this.purpose,
    this.notes = '',
    this.orderPassed,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'purpose': purpose,
    'notes': notes,
    'orderPassed': orderPassed,
  };

  factory HearingEntry.fromJson(Map<String, dynamic> json) => HearingEntry(
    id: json['id'],
    date: DateTime.parse(json['date']),
    purpose: json['purpose'],
    notes: json['notes'] ?? '',
    orderPassed: json['orderPassed'],
  );
}

class LegalCase {
  final String id;
  String caseNumber;
  String title;
  String clientId;
  String clientName;
  CaseType caseType;
  CaseStatus status;
  String court;
  String? judge;
  String? opposingParty;
  String? opposingAdvocate;
  DateTime filingDate;
  DateTime? nextHearingDate;
  String? courtRoom;
  String description;
  List<CaseDocument> documents;
  List<CaseTask> tasks;
  List<HearingEntry> hearingHistory;
  List<StageEntry> stageHistory;
  String? notes;
  bool isUrgent;

  LegalCase({
    required this.id,
    required this.caseNumber,
    required this.title,
    required this.clientId,
    required this.clientName,
    required this.caseType,
    this.status = CaseStatus.active,
    required this.court,
    this.judge,
    this.opposingParty,
    this.opposingAdvocate,
    required this.filingDate,
    this.nextHearingDate,
    this.courtRoom,
    this.description = '',
    this.documents = const [],
    this.tasks = const [],
    this.hearingHistory = const [],
    this.stageHistory = const [],
    this.notes,
    this.isUrgent = false,
  });

  /// Current stage (last entry in stageHistory, or filing if empty)
  CaseStage get currentStage =>
    stageHistory.isEmpty ? CaseStage.filing : stageHistory.last.stage;

  /// Days the case has been alive since filing
  int get caseAgeInDays => DateTime.now().difference(filingDate).inDays;

  String get caseAgeFriendly {
    final days = caseAgeInDays;
    if (days < 30) return '${days}d';
    if (days < 365) return '${(days / 30).floor()}m ${days % 30}d';
    final years = (days / 365).floor();
    final months = ((days % 365) / 30).floor();
    return months > 0 ? '${years}y ${months}m' : '${years}y';
  }

  /// Days spent in current stage
  int get daysInCurrentStage {
    if (stageHistory.isEmpty) return caseAgeInDays;
    return DateTime.now().difference(stageHistory.last.enteredOn).inDays;
  }

  /// Health: 0=good 1=warning 2=critical
  int get stageHealthLevel {
    final stage = currentStage;
    if (stage == CaseStage.decided) return 0;
    final days = daysInCurrentStage;
    final expected = stage.expectedDays;
    if (days <= expected) return 0;
    if (days <= expected * 2) return 1;
    return 2;
  }

  Color get stageHealthColor {
    switch (stageHealthLevel) {
      case 0: return const Color(0xFF10B981); // green
      case 1: return const Color(0xFFF59E0B); // amber
      default: return const Color(0xFFEF4444); // red
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'caseNumber': caseNumber,
    'title': title,
    'clientId': clientId,
    'clientName': clientName,
    'caseType': caseType.index,
    'status': status.index,
    'court': court,
    'judge': judge,
    'opposingParty': opposingParty,
    'opposingAdvocate': opposingAdvocate,
    'filingDate': filingDate.toIso8601String(),
    'nextHearingDate': nextHearingDate?.toIso8601String(),
    'courtRoom': courtRoom,
    'description': description,
    'documents': documents.map((d) => d.toJson()).toList(),
    'tasks': tasks.map((t) => t.toJson()).toList(),
    'hearingHistory': hearingHistory.map((h) => h.toJson()).toList(),
    'stageHistory': stageHistory.map((s) => s.toJson()).toList(),
    'notes': notes,
    'isUrgent': isUrgent,
  };

  factory LegalCase.fromJson(Map<String, dynamic> json) => LegalCase(
    id: json['id'],
    caseNumber: json['caseNumber'],
    title: json['title'],
    clientId: json['clientId'],
    clientName: json['clientName'],
    caseType: CaseType.values[json['caseType'] ?? 0],
    status: CaseStatus.values[json['status'] ?? 0],
    court: json['court'],
    judge: json['judge'],
    opposingParty: json['opposingParty'],
    opposingAdvocate: json['opposingAdvocate'],
    filingDate: DateTime.parse(json['filingDate']),
    nextHearingDate: json['nextHearingDate'] != null ? DateTime.parse(json['nextHearingDate']) : null,
    courtRoom: json['courtRoom'],
    description: json['description'] ?? '',
    documents: (json['documents'] as List? ?? []).map((d) => CaseDocument.fromJson(d)).toList(),
    tasks: (json['tasks'] as List? ?? []).map((t) => CaseTask.fromJson(t)).toList(),
    hearingHistory: (json['hearingHistory'] as List? ?? []).map((h) => HearingEntry.fromJson(h)).toList(),
    stageHistory: (json['stageHistory'] as List? ?? []).map((s) => StageEntry.fromJson(s)).toList(),
    notes: json['notes'],
    isUrgent: json['isUrgent'] ?? false,
  );
}
