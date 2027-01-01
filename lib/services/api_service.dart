import 'dart:convert';
import 'package:http/http.dart' as http;

const String WEB_APP_URL = 'https://script.google.com/macros/s/AKfycbwXWTcyd0WkNRAw-Xw5-tXXmnRdXXFQTS3z6nt0oCMj0eBrKHkt301SQvl48f8PJ_jyVA/exec';

class ApiService {
  static Future<Map<String, dynamic>> call(
    String method,
    List<dynamic> args,
  ) async {
    try {
      final res = await http.post(
        Uri.parse(WEB_APP_URL),
        headers: {'Content-Type': 'text/plain'},
        body: jsonEncode({'method': method, 'args': args}),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'خطای شبکه: $e'};
    }
  }
}