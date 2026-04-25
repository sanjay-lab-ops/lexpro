import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:intl/intl.dart';

class ExtractedCaseInfo {
  final String? caseNumber;
  final String? courtName;
  final String? clientName;
  final DateTime? nextHearingDate;
  final DateTime? orderDate;
  final String? judgeName;
  final String? rawText;
  final List<String> detectedDates;

  ExtractedCaseInfo({
    this.caseNumber,
    this.courtName,
    this.clientName,
    this.nextHearingDate,
    this.orderDate,
    this.judgeName,
    this.rawText,
    this.detectedDates = const [],
  });
}

class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> scanImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognized = await _recognizer.processImage(inputImage);
    return recognized.text;
  }

  ExtractedCaseInfo extractCaseInfo(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final fullText = lines.join(' ');

    // Case number patterns: OS/234/2024, CC No.567/2024, CRL.P 123/2024, etc.
    final caseNumRegex = RegExp(
      r'(?:case\s*(?:no\.?|number)?[:.]?\s*)?'
      r'([A-Z]{1,5}[./\s]?(?:No\.?\s*)?\d{1,5}[/\s]\d{4})',
      caseSensitive: false,
    );
    final caseNumMatch = caseNumRegex.firstMatch(fullText);
    final caseNumber = caseNumMatch?.group(1)?.trim();

    // Court name detection
    String? courtName;
    final courtKeywords = [
      'High Court', 'District Court', 'City Civil Court', 'Family Court',
      'Sessions Court', 'Magistrate Court', 'Consumer Forum', 'Labour Court',
      'Tribunal', 'NCLT', 'DRT', 'ITAT', 'RERA', 'Principal'
    ];
    for (final line in lines) {
      if (courtKeywords.any((k) => line.contains(k))) {
        courtName = line.length > 80 ? line.substring(0, 80) : line;
        break;
      }
    }

    // Date patterns: DD/MM/YYYY, DD-MM-YYYY, DD.MM.YYYY, "15th January 2025"
    final dateRegex = RegExp(
      r'(\d{1,2}[/.\-]\d{1,2}[/.\-]\d{4})|'
      r'(\d{1,2}(?:st|nd|rd|th)?\s+(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|'
      r'May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|'
      r'Nov(?:ember)?|Dec(?:ember)?)\s+\d{4})',
      caseSensitive: false,
    );
    final allDateMatches = dateRegex.allMatches(fullText);
    final detectedDates = allDateMatches
        .map((m) => m.group(0)!.trim())
        .toSet()
        .toList();

    // Next hearing date — look for "next date", "adjourned to", "posted to"
    DateTime? nextHearingDate;
    final nextDateRegex = RegExp(
      r'(?:next\s+(?:date|hearing)|adjourned\s+to|posted\s+(?:to|on)|'
      r'listed\s+(?:on|for)|fixed\s+(?:on|for))[:\s.]*'
      r'(\d{1,2}[/.\-]\d{1,2}[/.\-]\d{4})',
      caseSensitive: false,
    );
    final nextMatch = nextDateRegex.firstMatch(fullText);
    if (nextMatch != null) {
      nextHearingDate = _parseDate(nextMatch.group(1)!);
    }

    // Order/document date — typically at top of document
    DateTime? orderDate;
    if (detectedDates.isNotEmpty) {
      orderDate = _parseDate(detectedDates.first);
    }

    // Judge name: "Before Hon'ble", "Coram:", "In the court of"
    String? judgeName;
    final judgeRegex = RegExp(
      r"(?:before\s+hon'?ble|coram\s*:)\s*([A-Z][a-zA-Z\s.]{5,50})",
      caseSensitive: false,
    );
    final judgeMatch = judgeRegex.firstMatch(fullText);
    if (judgeMatch != null) {
      judgeName = judgeMatch.group(1)?.trim();
    }

    // Client/party name — look for "Vs.", "Versus", petitioner/respondent
    String? clientName;
    final vsRegex = RegExp(
      r'^([A-Z][A-Za-z\s.]{3,40})\s+(?:Vs?\.?|Versus)',
      caseSensitive: false,
      multiLine: true,
    );
    final vsMatch = vsRegex.firstMatch(text);
    if (vsMatch != null) {
      clientName = vsMatch.group(1)?.trim();
    }

    return ExtractedCaseInfo(
      caseNumber: caseNumber,
      courtName: courtName,
      clientName: clientName,
      nextHearingDate: nextHearingDate,
      orderDate: orderDate,
      judgeName: judgeName,
      rawText: text,
      detectedDates: detectedDates,
    );
  }

  DateTime? _parseDate(String dateStr) {
    final formats = [
      DateFormat('dd/MM/yyyy'),
      DateFormat('d/M/yyyy'),
      DateFormat('dd-MM-yyyy'),
      DateFormat('dd.MM.yyyy'),
      DateFormat('d MMMM yyyy'),
      DateFormat('dd MMMM yyyy'),
    ];
    for (final fmt in formats) {
      try {
        return fmt.parseStrict(dateStr.trim());
      } catch (_) {}
    }
    return null;
  }

  void dispose() => _recognizer.close();
}
