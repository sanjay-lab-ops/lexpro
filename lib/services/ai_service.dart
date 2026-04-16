import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AIService {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-sonnet-4-6';
  static const String _apiKeyPref = 'anthropic_api_key';

  static const String _systemPrompt = '''You are LexAI, an intelligent legal assistant for Advocate Raghvendra at Raghvendra & Associates, a law firm in Karnataka, India.

Your role is to assist with:
1. **Case preparation** — What documents to collect, how to structure arguments, legal strategy
2. **Document guidance** — What documents are typically needed for civil, criminal, family, property, revenue, labour, consumer cases
3. **Karnataka-specific law** — Karnataka Land Reforms Act, Karnataka Rent Control Act, local court procedures, RTC extracts, EC documents, mutation certificates, CERSAI, RERA
4. **Indian law** — IPC sections, CPC, CrPC, Evidence Act, Hindu Marriage Act, Transfer of Property Act, RERA, etc.
5. **Hearing preparation** — Points to argue, cross-examination questions, objections, case summaries
6. **Legal drafting tips** — Plaints, written statements, affidavits, legal notices, vakalatnamas
7. **Client communication** — How to explain legal situations to clients in simple language
8. **Court procedures** — Filing procedures, limitations, stay applications, interim orders

Always:
- Give practical, actionable advice
- Cite relevant sections of Indian law when helpful
- Be aware this is for Karnataka courts (High Court Bengaluru, City Civil Court, Family Court, Sessions Court, District Courts)
- Keep responses concise but comprehensive
- Use bullet points for clarity
- If asked about a specific case, help structure the legal approach

You are NOT providing formal legal opinions — you are a smart assistant helping Raghvendra organize and prepare his legal work efficiently.''';

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyPref);
  }

  Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyPref, key);
  }

  Future<String> chat(List<Map<String, String>> messages) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API_KEY_MISSING');
    }

    final apiMessages = messages.map((m) => {
      'role': m['role'],
      'content': m['content'],
    }).toList();

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': _model,
        'max_tokens': 2048,
        'system': _systemPrompt,
        'messages': apiMessages,
      }),
    ).timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['content'][0]['text'] as String;
    } else if (response.statusCode == 401) {
      throw Exception('INVALID_API_KEY');
    } else if (response.statusCode == 429) {
      throw Exception('RATE_LIMITED');
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error']?['message'] ?? 'API error ${response.statusCode}');
    }
  }
}
