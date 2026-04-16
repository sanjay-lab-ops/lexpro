import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/client_model.dart';

class ClientsProvider with ChangeNotifier {
  List<Client> _clients = [];
  final _uuid = const Uuid();

  List<Client> get clients => _clients;

  Future<void> loadClients() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('clients');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _clients = decoded.map((e) => Client.fromJson(e)).toList();
    } else {
      _clients = _getSampleClients();
      await saveClients();
    }
    notifyListeners();
  }

  Future<void> saveClients() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('clients', jsonEncode(_clients.map((c) => c.toJson()).toList()));
  }

  Future<void> addClient(Client client) async {
    _clients.add(client);
    await saveClients();
    notifyListeners();
  }

  Future<void> updateClient(Client updated) async {
    final idx = _clients.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      _clients[idx] = updated;
      await saveClients();
      notifyListeners();
    }
  }

  Future<void> deleteClient(String id) async {
    _clients.removeWhere((c) => c.id == id);
    await saveClients();
    notifyListeners();
  }

  Client? getClientById(String id) {
    try {
      return _clients.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  String generateId() => _uuid.v4();

  List<Client> _getSampleClients() {
    final now = DateTime.now();
    return [
      Client(
        id: 'client-1',
        name: 'Ramesh Kumar',
        phone: '9845012345',
        email: 'ramesh.kumar@email.com',
        address: '45, MG Road, Bengaluru - 560001',
        type: ClientType.individual,
        addedDate: now.subtract(const Duration(days: 120)),
        caseIds: [],
      ),
      Client(
        id: 'client-2',
        name: 'Suresh Reddy',
        phone: '9876543210',
        email: 'suresh.reddy@email.com',
        address: '12, Koramangala, Bengaluru - 560034',
        type: ClientType.individual,
        addedDate: now.subtract(const Duration(days: 200)),
        caseIds: [],
      ),
      Client(
        id: 'client-3',
        name: 'Mahesh Gowda',
        phone: '9901234567',
        address: '78, Jayanagar, Bengaluru - 560041',
        type: ClientType.individual,
        addedDate: now.subtract(const Duration(days: 60)),
        caseIds: [],
      ),
    ];
  }
}
