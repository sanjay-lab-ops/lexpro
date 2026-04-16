enum ReminderType { hearing, documentDeadline, clientMeeting, courtFee, taskDue, general }

extension ReminderTypeExtension on ReminderType {
  String get label {
    switch (this) {
      case ReminderType.hearing: return 'Hearing';
      case ReminderType.documentDeadline: return 'Document Deadline';
      case ReminderType.clientMeeting: return 'Client Meeting';
      case ReminderType.courtFee: return 'Court Fee';
      case ReminderType.taskDue: return 'Task Due';
      case ReminderType.general: return 'General';
    }
  }

  String get icon {
    switch (this) {
      case ReminderType.hearing: return '⚖️';
      case ReminderType.documentDeadline: return '📄';
      case ReminderType.clientMeeting: return '👤';
      case ReminderType.courtFee: return '💰';
      case ReminderType.taskDue: return '✅';
      case ReminderType.general: return '🔔';
    }
  }
}

class Reminder {
  final String id;
  String title;
  String description;
  ReminderType type;
  DateTime dateTime;
  String? caseId;
  String? caseName;
  bool isRead;
  bool isDismissed;

  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.dateTime,
    this.caseId,
    this.caseName,
    this.isRead = false,
    this.isDismissed = false,
  });

  bool get isOverdue => dateTime.isBefore(DateTime.now()) && !isDismissed;
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month && dateTime.day == now.day;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'type': type.index,
    'dateTime': dateTime.toIso8601String(),
    'caseId': caseId,
    'caseName': caseName,
    'isRead': isRead,
    'isDismissed': isDismissed,
  };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    type: ReminderType.values[json['type'] ?? 0],
    dateTime: DateTime.parse(json['dateTime']),
    caseId: json['caseId'],
    caseName: json['caseName'],
    isRead: json['isRead'] ?? false,
    isDismissed: json['isDismissed'] ?? false,
  );
}
