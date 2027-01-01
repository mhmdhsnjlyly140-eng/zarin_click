
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'main_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isRegister = false;
  bool loading = false;
  bool obscure = true;

  final email = TextEditingController();
  final password = TextEditingController();
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone = TextEditingController();
  final birthday = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    firstName.dispose();
    lastName.dispose();
    phone.dispose();
    birthday.dispose();
    super.dispose();
  }

  void showMessage(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showMessage('ایمیل و رمز عبور را وارد کنید');
      return;
    }

    if (isRegister &&
        (firstName.text.trim().isEmpty ||
            lastName.text.trim().isEmpty ||
            phone.text.trim().isEmpty ||
            birthday.text.trim().isEmpty)) {
      showMessage('تمام اطلاعات را وارد کنید');
      return;
    }

    setState(() => loading = true);

    try {
      final result = isRegister
          ? await ApiService.register(
              email: email.text.trim(),
              password: password.text,
              firstName: firstName.text.trim(),
              lastName: lastName.text.trim(),
              phone: phone.text.trim(),
              birthday: birthday.text.trim(),
            )
          : await ApiService.login(
              email.text.trim(),
              password.text,
            );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = (result['token'] ?? '').toString();

        if (token.isEmpty) {
          showMessage('سرور توکن ورود معتبر برنگرداند');
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(
              token: token,
              isAdmin: result['isAdmin'] == true,
            ),
          ),
        );
      } else {
        showMessage(
          result['message']?.toString() ?? 'عملیات ناموفق بود',
        );
      }
    } catch (e) {
      if (mounted) showMessage(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget input(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(
                  Icons.ads_click,
                  size: 75,
                  color: Color(0xFF14243A),
                ),
                const SizedBox(height: 12),
                const Text(
                  'زرین کلیک',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14243A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRegister ? 'ساخت حساب کاربری' : 'ورود به حساب کاربری',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),
                if (isRegister) ...[
                  input(firstName, 'نام', Icons.person),
                  input(lastName, 'نام خانوادگی', Icons.person_outline),
                  input(
                    phone,
                    'شماره تلفن',
                    Icons.phone,
                    type: TextInputType.phone,
                  ),
                  input(
                    birthday,
                    'تاریخ تولد شمسی',
                    Icons.calendar_month,
                  ),
                ],
                input(
                  email,
                  'ایمیل',
                  Icons.email_outlined,
                  type: TextInputType.emailAddress,
                ),
                TextField(
                  controller: password,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'رمز عبور',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => obscure = !obscure);
                      },
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14243A),
                      foregroundColor: Colors.white,
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(isRegister ? 'ثبت نام' : 'ورود'),
                  ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() => isRegister = !isRegister),
                  child: Text(
                    isRegister
                        ? 'حساب دارید؟ وارد شوید'
                        : 'حساب ندارید؟ ثبت نام کنید',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
