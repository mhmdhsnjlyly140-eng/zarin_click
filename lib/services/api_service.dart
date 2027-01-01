
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const String WEB_APP_URL =
    'https://script.google.com/macros/s/AKfycbwXWTcyd0WkNRAw-Xw5-tXXmnRdXXFQTS3z6nt0oCMj0eBrKHkt301SQvl48f8PJ_jyVA/exec';

class ApiService {
  static Future<Map<String, dynamic>> call(
    String method,
    List<dynamic> args,
  ) async {
    final client = http.Client();

    try {
      final request = http.Request(
        'POST',
        Uri.parse(WEB_APP_URL),
      );

      request.headers['Content-Type'] =
          'text/plain;charset=utf-8';

      request.body = jsonEncode({
        'method': method,
        'args': args,
      });

      // تغییر مسیر را خودمان مدیریت می‌کنیم.
      request.followRedirects = false;

      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(
        streamedResponse,
      );

      debugPrint('First Status: ${response.statusCode}');
      debugPrint('First Headers: ${response.headers}');
      debugPrint('First Body: ${response.body}');

      http.Response finalResponse = response;

      if (response.statusCode == 302 ||
          response.statusCode == 301 ||
          response.statusCode == 303) {
        final location = response.headers['location'];

        if (location == null || location.isEmpty) {
          return {
            'success': false,
            'message': 'آدرس مقصد ریدایرکت دریافت نشد.',
          };
        }

        final target = Uri.parse(WEB_APP_URL).resolve(location);

        final redirectedResponse = await client.get(target);

        finalResponse = redirectedResponse;

        debugPrint('Final Status: ${finalResponse.statusCode}');
        debugPrint('Final Body: ${finalResponse.body}');
      }

      if (finalResponse.statusCode != 200) {
        return {
          'success': false,
          'message':
              'خطای سرور: ${finalResponse.statusCode}',
        };
      }

      final body = finalResponse.body.trim();

      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'پاسخ سرور خالی است.',
        };
      }

      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'success': false,
        'message': 'فرمت پاسخ سرور معتبر نیست.',
      };
    } catch (e) {
      debugPrint('API Error: $e');

      return {
        'success': false,
        'message': 'خطای شبکه: $e',
      };
    } finally {
      client.close();
    }
  }
}
