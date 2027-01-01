
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycbwXWTcyd0WkNRAw-Xw5-tXXmnRdXXFQTS3z6nt0oCMj0eBrKHkt301SQvl48f8PJ_jyVA/exec';

  static Future<Map<String, dynamic>> call(
    String method, [
    Map<String, dynamic> args = const {},
  ]) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'method': method,
          'args': args,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('خطای سرور: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data is Map<String, dynamic>) {
        return data;
      }

      throw Exception('پاسخ سرور معتبر نیست');
    } catch (e) {
      throw Exception('ارتباط با سرور برقرار نشد: $e');
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) {
    return call('login', {
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String birthday,
  }) {
    return call('register', {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'birthday': birthday,
    });
  }

  static Future<Map<String, dynamic>> getAppData(String token) {
    return call('getAppData', {'token': token});
  }

  static Future<Map<String, dynamic>> getProfile(String token) {
    return call('getProfile', {'token': token});
  }

  static Future<Map<String, dynamic>> createDeposit({
    required String token,
    required int amount,
    required String trackingCode,
  }) {
    return call('createDeposit', {
      'token': token,
      'amount': amount,
      'trackingCode': trackingCode,
    });
  }

  static Future<Map<String, dynamic>> createWithdraw({
    required String token,
    required int amount,
  }) {
    return call('createWithdraw', {
      'token': token,
      'amount': amount,
    });
  }

  static Future<Map<String, dynamic>> updateCard({
    required String token,
    required String cardNumber,
    required String cardOwner,
  }) {
    return call('updateCard', {
      'token': token,
      'cardNumber': cardNumber,
      'cardOwner': cardOwner,
    });
  }

  static Future<Map<String, dynamic>> createTicket({
    required String token,
    required String subject,
    required String body,
  }) {
    return call('createTicket', {
      'token': token,
      'subject': subject,
      'body': body,
    });
  }

  static Future<Map<String, dynamic>> getAdminData(String token) {
    return call('getAdminData', {'token': token});
  }
}
