import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GroqService {
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  
  Future<String> refineText(String rawText) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key Groq tidak ditemukan di .env');
    }

    final headers = {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    };

    final prompt = '''
Rapikan teks hasil dikte berikut agar menjadi kalimat laporan logbook KKN yang formal, baku, dan jelas.
Hanya kembalikan teks hasil perbaikannya saja, tanpa tambahan kalimat pengantar atau penjelasan.

Teks mentah:
"$rawText"
''';

    final body = jsonEncode({
      'model': 'llama-3.1-8b-instant',
      'messages': [
        {
          'role': 'system',
          'content': 'Anda adalah asisten cerdas yang bertugas merapikan kalimat laporan agar formal dan baku dalam bahasa Indonesia.'
        },
        {
          'role': 'user',
          'content': prompt
        }
      ],
      'temperature': 0.3,
    });

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final content = json['choices'][0]['message']['content'] as String;
        return content.trim();
      } else {
        throw Exception('Gagal memanggil Groq API: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error saat menghubungi Groq: $e');
    }
  }
}
