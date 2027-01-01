import 'dart:convert';
import 'package:http/http.dart' as http;

const String WEB_APP_URL = 'https://script.google.com/macros/s/AKfycbxkOvfZ3f-XGlJx9Qv7KWDFCktt3rD4PS14_qcet8h_csj48kDUiAme8Cdy6HqmvWChiQ/exec';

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