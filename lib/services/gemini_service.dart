import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  static bool get isConfigured => _apiKey.isNotEmpty;

  static Future<String> generateResponse({
    required String prompt,
    required String systemInstruction,
    required List<Map<String, String>> history,
  }) async {
    if (!isConfigured) {
      throw Exception('Gemini API key not configured');
    }

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey'
      );

      // Map history to Gemini API format
      final List<Map<String, dynamic>> contents = [];
      for (final msg in history) {
        contents.add({
          'role': msg['role'] == 'user' ? 'user' : 'model',
          'parts': [
            {'text': msg['content']}
          ],
        });
      }

      // Add the current prompt
      contents.add({
        'role': 'user',
        'parts': [
          {'text': prompt}
        ],
      });

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': contents,
          'systemInstruction': {
            'parts': [
              {'text': systemInstruction}
            ]
          },
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 800,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final candidate = data['candidates']?[0];
        final text = candidate['content']?['parts']?[0]['text'];
        if (text != null) {
          return text.toString().trim();
        }
      }
      throw Exception('Failed to generate content: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gemini API Error: $e');
    }
  }
}
