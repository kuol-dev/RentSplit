import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/api_record.dart';

class ApiService {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const _translateUrl = 'https://libretranslate.com/translate';

  Future<List<ApiRecord>> fetchRecords() async {
    final uri = Uri.parse('$_baseUrl/posts');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load API records (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(ApiRecord.fromJson).toList();
  }

  Future<String> translateText(
    String text, {
    String targetLanguage = 'en',
  }) async {
    if (text.trim().isEmpty) return text;

    final response = await http.post(
      Uri.parse(_translateUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'q': text,
        'source': 'auto',
        'target': targetLanguage,
        'format': 'text',
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Translation failed (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['translatedText'] as String? ?? text;
  }

  Future<List<ApiRecord>> translateRecordsToEnglish(
    List<ApiRecord> records,
  ) async {
    final translated = <ApiRecord>[];
    for (final record in records) {
      final title = await translateText(record.title);
      final body = await translateText(record.body);
      translated.add(record.copyWith(title: title, body: body));
    }
    return translated;
  }
}
