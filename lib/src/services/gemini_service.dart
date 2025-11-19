import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _model = 'gemini-2.5-flash';
  static final String _baseUrl =
      'https://generativelanguage.googleapis.com/v1/models/$_model:generateContent';

  final _apiKey = dotenv.env['GEMINI_API_KEY'];

  /// Generate AI text using Gemini 2.5 Flash
  Future<String> generateAIText(String userPrompt) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      return 'Error: Missing Gemini API key. Please check your .env file.';
    }

    try {
      final uri = Uri.parse('$_baseUrl?key=$_apiKey');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": userPrompt}
              ]
            }
          ]
        }),
      );

      print('🧠 Gemini Request: $userPrompt');
      print('📡 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text =
            data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        print('✅ Gemini Response: $text');
        return text.isNotEmpty ? text : '⚠️ No response from Gemini.';
      } else {
        print('❌ Gemini Error: ${response.body}');
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      print('💥 Gemini Exception: $e');
      return 'Gemini API Error: $e';
    }
  }

  String getPrompt(String action, String text) {
    switch (action) {
      case 'Summarize':
        return "Summarize this note briefly and clearly:\n$text";
      case 'Expand':
        return "Expand on this note with more helpful details and examples:\n$text";
      case 'Improve':
        return "Improve grammar, tone, and structure of this note:\n$text";
      default:
        return text;
    }
  }
}
