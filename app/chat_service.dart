import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ChatService {
  Future<String> sendMessage({
    required String message,
    required String personality,
    List<Map<String, String>> history = const [],
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/chat');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'message': message,
            'personality': personality,
            'history': history,
          }),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Server error ${response.statusCode}: ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['reply'] as String?) ?? 'အဖြေမရရှိသေးပါ။ ထပ်ကြိုးစားကြည့်ပါနော်။';
  }
}
