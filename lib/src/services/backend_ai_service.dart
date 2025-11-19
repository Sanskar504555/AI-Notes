import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendAIService {
  static const baseUrl = "http://192.168.1.10:3000";

  Future<String> sendAction(String action, String text) async {
    final url = Uri.parse("$baseUrl/api/ai");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "action": action,
        "text": text,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["text"] ?? "No response";
    } else {
      throw Exception(
          "Backend Error: ${response.statusCode} - ${response.body}");
    }
  }
}