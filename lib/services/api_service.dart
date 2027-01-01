
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycbwXWTcyd0WkNRAw-Xw5-tXXmnRdXXFQTS3z6nt0oCMj0eBrKHkt301SQvl48f8PJ_jyVA/exec';

  static Future<Map<String, dynamic>> call(
    String method, [
    Map<String, dynamic> args = const {},
  ]) async {
    final client = http.Client();

    try {
      final request = http.Request(
        'POST',
        Uri.parse(baseUrl),
      );

      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'method': method,
        'args': args,
      });

      // ابتدا پاسخ اصلی را بدون دنبال‌کردن خودکار Redirect می‌گیریم.
      request.followRedirects = false;

      var response = await client
          .send(request)
          .timeout(const Duration(seconds: 30));

      var result = await http.Response.fromStream(response);

      // مدیریت تغییر مسیر Google Apps Script
      for (int i = 0; i < 5; i++) {
        if ([301, 302, 303, 307, 308]
            .contains(result.statusCode)) {
          final location = result.headers['location'];

          if (location == null || location.isEmpty) {
            throw Exception(
              'سرور تغییر مسیر داده اما آدرس مقصد را نفرستاده است.',
            );
          }

          final redirectUrl =
              Uri.parse(baseUrl).resolve(location);

          final redirectRequest = http.Request(
            'GET',
            redirectUrl,
          );

          redirectRequest.followRedirects = true;

          response = await client
              .send(redirectRequest)
              .timeout(const Duration(seconds: 30));

          result = await http.Response.fromStream(response);
        } else {
          break;
        }
      }

      if (result.statusCode != 200) {
        throw Exception(
          'خطای سرور: ${result.statusCode}\n${result.body}',
        );
      }

      final data = jsonDecode(result.body);

      if (data is Map<String, dynamic>) {
        return data;
      }

      throw Exception('پاسخ سرور معتبر نیست.');

    } catch (e) {
      throw Exception('ارتباط با سرور برقرار نشد: $e');
    } finally {
      client.close();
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
