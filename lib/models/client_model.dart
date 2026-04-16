enum ClientType { individual, company, government }

class Client {
  final String id;
  String name;
  String phone;
  String? email;
  String? address;
  ClientType type;
  String? aadharNumber;
  String? panNumber;
  String? notes;
  DateTime addedDate;
  List<String> caseIds;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.type = ClientType.individual,
    this.aadharNumber,
    this.panNumber,
    this.notes,
    required this.addedDate,
    this.caseIds = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'type': type.index,
    'aadharNumber': aadharNumber,
    'panNumber': panNumber,
    'notes': notes,
    'addedDate': addedDate.toIso8601String(),
    'caseIds': caseIds,
  };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'],
    name: json['name'],
    phone: json['phone'],
    email: json['email'],
    address: json['address'],
    type: ClientType.values[json['type'] ?? 0],
    aadharNumber: json['aadharNumber'],
    panNumber: json['panNumber'],
    notes: json['notes'],
    addedDate: DateTime.parse(json['addedDate']),
    caseIds: List<String>.from(json['caseIds'] ?? []),
  );
}
