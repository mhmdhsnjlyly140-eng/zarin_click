import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'main_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool loading = false;
  String msg = '';

  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final fnCtrl = TextEditingController();
  final lnCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final birthCtrl = TextEditingController();

  Future<void> submit() async {
    setState(() {
      loading = true;
      msg = '';
    });

    try {
      Map<String, dynamic> r;
      if (isLogin) {
        r = await ApiService.call('loginUser', [
          emailCtrl.text.trim(),
          passCtrl.text,
        ]);
      } else {
        r = await ApiService.call('registerUser', [
          emailCtrl.text.trim(),
          passCtrl.text,
          fnCtrl.text.trim(),
          lnCtrl.text.trim(),
          phoneCtrl.text.trim(),
          birthCtrl.text.trim(),
        ]);
      }

      if (r['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', r['token']);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainScreen(token: r['token'])),
        );
      } else {
        setState(() => msg = r['message'] ?? 'خطا');
      }
    } catch (e) {
      setState(() => msg = 'خطای شبکه');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const Text(
                '✦ زرین کلیک',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFa78bfa),
                ),
              ),
              const Text(
                'پلتفرم تبلیغات و کسب درآمد',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF141a2e),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      isLogin ? 'ورود به حساب' : 'ایجاد حساب کاربری',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _field('ایمیل', emailCtrl,
                        keyboard: TextInputType.emailAddress),
                    _field('رمز عبور (۸ رقم)', passCtrl,
                        obscure: true, keyboard: TextInputType.number),
                    if (!isLogin) ...[
                      _field('نام', fnCtrl),
                      _field('نام خانوادگی', lnCtrl),
                      _field('شماره تلفن', phoneCtrl,
                          keyboard: TextInputType.phone),
                      _field('تاریخ تولد', birthCtrl),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: loading ? null : submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7c3aed),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text(
                                isLogin ? 'ورود' : 'ثبت نام',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),
                      ),
                    ),
                    if (msg.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(msg,
                            style: const TextStyle(color: Colors.orange)),
                      ),
                    TextButton(
                      onPressed: () => setState(() {
                        isLogin = !isLogin;
                        msg = '';
                      }),
                      child: Text(
                        isLogin
                            ? 'حساب نداری؟ ثبت‌نام کن'
                            : 'قبلاً ثبت‌نام کردی؟ وارد شو',
                        style: const TextStyle(color: Color(0xFF06b6d4)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {bool obscure = false, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label,
          filled: true,
          fillColor: const Color(0xFF1c2238),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}