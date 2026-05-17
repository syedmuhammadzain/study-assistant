import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // Get a free API key at: console.groq.com
  static const _apiKey = 'YOUR_GROQ_API_KEY_HERE';
  static const _model = 'llama-3.3-70b-versatile';
  static const _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String> sendMessage({
    required List<Map<String, String>> messages,
    String systemPrompt = 'You are a helpful AI study assistant.',
    int maxTokens = 1000,
  }) async {
    try {
      final body = <String, dynamic>{
        'model': _model,
        'max_tokens': maxTokens,
        'temperature': 0.7,
        'messages': [
          if (systemPrompt.isNotEmpty)
            {'role': 'system', 'content': systemPrompt},
          ...messages,
        ],
      };

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        final err = jsonDecode(response.body);
        return 'Error ${response.statusCode}: ${err['error']?['message'] ?? 'Unknown error'}';
      }
    } catch (e) {
      return 'Network error: $e';
    }
  }
}
