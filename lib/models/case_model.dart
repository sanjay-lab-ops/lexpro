enum CaseStatus { active, hearing, adjourned, disposed, won, lost }
enum CaseType { civil, criminal, family, property, labour, consumer, constitutional, revenue, other }
enum TaskPriority { low, medium, high, urgent }
enum TaskStatus { pending, inProgress, completed }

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

  CaseDocument({
    required this.id,
    required this.name,
    required this.description,
    this.isObtained = false,
    this.isFiled = false,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'isObtained': isObtained,
    'isFiled': isFiled,
    'notes': notes,
  };

  factory CaseDocument.fromJson(Map<String, dynamic> json) => CaseDocument(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    isObtained: json['isObtained'] ?? false,
    isFiled: json['isFiled'] ?? false,
    notes: json['notes'],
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
    this.notes,
    this.isUrgent = false,
  });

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
    notes: json['notes'],
    isUrgent: json['isUrgent'] ?? false,
  );
}
