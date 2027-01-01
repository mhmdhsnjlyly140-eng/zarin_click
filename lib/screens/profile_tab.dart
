
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProfileTab extends StatefulWidget {
  final String token;

  const ProfileTab({super.key, required this.token});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool loading = true;
  Map<String, dynamic> user = {};

  final cardNumber = TextEditingController();
  final cardOwner = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    cardNumber.dispose();
    cardOwner.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadProfile() async {
    try {
      final result = await ApiService.getProfile(widget.token);

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['user'];
        if (data is Map) {
          setState(() {
            user = Map<String, dynamic>.from(data);
            cardNumber.text = (user['cardNumber'] ?? '').toString();
            cardOwner.text = (user['cardOwner'] ?? '').toString();
          });
        }
      }
    } catch (_) {
      if (mounted) message('دریافت پروفایل ناموفق بود');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget info(String label, dynamic value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF14243A)),
        title: Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        subtitle: Text(
          value?.toString().isNotEmpty == true
              ? value.toString()
              : 'ثبت نشده',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<void> saveCard() async {
    if (cardNumber.text.trim().length != 16 ||
        !RegExp(r'^[0-9]+$').hasMatch(cardNumber.text.trim()) ||
        cardOwner.text.trim().isEmpty) {
      message('شماره کارت ۱۶ رقمی و نام صاحب کارت را وارد کنید');
      return;
    }

    try {
      final result = await ApiService.updateCard(
        token: widget.token,
        cardNumber: cardNumber.text.trim(),
        cardOwner: cardOwner.text.trim(),
      );

      if (!mounted) return;

      message(
        result['message']?.toString() ??
            (result['success'] == true
                ? 'اطلاعات کارت ذخیره شد'
                : 'ذخیره کارت ناموفق بود'),
      );
    } catch (e) {
      if (mounted) message(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'پروفایل من',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14243A),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0xFF14243A),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFFFFC857),
                        size: 45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  info('نام', user['firstName'], Icons.person),
                  info('نام خانوادگی', user['lastName'], Icons.person_outline),
                  info('ایمیل', user['email'], Icons.email),
                  info('شماره تلفن', user['phone'], Icons.phone),
                  info('تاریخ تولد', user['birthday'], Icons.calendar_month),
                  const SizedBox(height: 20),
                  const Text(
                    'اطلاعات کارت بانکی',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardNumber,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    decoration: const InputDecoration(
                      labelText: 'شماره کارت',
                      prefixIcon: Icon(Icons.credit_card),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardOwner,
                    decoration: const InputDecoration(
                      labelText: 'نام صاحب کارت',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 15),
                  FilledButton(
                    onPressed: saveCard,
                    child: const Text('ذخیره اطلاعات کارت'),
                  ),
                  const SizedBox(height: 15),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.lock_reset),
                      title: const Text('تغییر رمز عبور'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChangePasswordScreen(token: widget.token),
                        ),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.support_agent),
                      title: const Text('ارسال تیکت پشتیبانی'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TicketScreen(token: widget.token),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  final String token;

  const ChangePasswordScreen({super.key, required this.token});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldPassword = TextEditingController();
  final newPassword = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    if (newPassword.text.length < 8) {
      message('رمز جدید باید حداقل ۸ کاراکتر باشد');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.call('changePassword', {
        'token': widget.token,
        'oldPassword': oldPassword.text,
        'newPassword': newPassword.text,
      });

      if (!mounted) return;

      message(result['message']?.toString() ?? 'عملیات انجام شد');

      if (result['success'] == true) Navigator.pop(context);
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تغییر رمز عبور')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: oldPassword,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'رمز عبور فعلی',
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: newPassword,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'رمز عبور جدید',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const CircularProgressIndicator()
                : const Text('تغییر رمز'),
          ),
        ],
      ),
    );
  }
}

class TicketScreen extends StatefulWidget {
  final String token;

  const TicketScreen({super.key, required this.token});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final subject = TextEditingController();
  final body = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    if (subject.text.trim().isEmpty || body.text.trim().isEmpty) {
      message('موضوع و متن تیکت را وارد کنید');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.createTicket(
        token: widget.token,
        subject: subject.text.trim(),
        body: body.text.trim(),
      );

      if (!mounted) return;

      message(result['message']?.toString() ?? 'درخواست ارسال شد');

      if (result['success'] == true) Navigator.pop(context);
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تیکت پشتیبانی')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: subject,
            decoration: const InputDecoration(
              labelText: 'موضوع',
              prefixIcon: Icon(Icons.subject),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: body,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'متن پیام',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const CircularProgressIndicator()
                : const Text('ارسال تیکت'),
          ),
        ],
      ),
    );
  }
}
