import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const String WEB_APP_URL = 'https://script.google.com/macros/s/AKfycbwXWTcyd0WkNRAw-Xw5-tXXmnRdXXFQTS3z6nt0oCMj0eBrKHkt301SQvl48f8PJ_jyVA/exec';

class ApiService {
  static Future<Map<String, dynamic>> call(
    String method,
    List<dynamic> args,
  ) async {
    try {
      final client = http.Client();
      final request = http.Request('POST', Uri.parse(WEB_APP_URL))
        ..headers['Content-Type'] = 'text/plain;charset=utf-8'
        ..body = jsonEncode({'method': method, 'args': args});

      final streamed = await client.send(request);
      final response = await http.Response.fromStream(streamed);
      client.close();

      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      final body = response.body.trim();
      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'پاسخ خالی از سرور (کد ${response.statusCode})',
        };
      }

      return jsonDecode(body);
    } catch (e) {
      return {'success': false, 'message': 'خطای شبکه: $e'};
    }
  }
}