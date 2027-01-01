import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'auth_screen.dart';
import 'admin_screen.dart';

class ProfileTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;

  const ProfileTab({
    super.key,
    required this.data,
    required this.token,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final u = data['user'];
    final isAdmin = data['isAdmin'] == true;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'پروفایل من',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141a2e),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${u['firstName'] ?? ''} ${u['lastName'] ?? ''}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                u['email'] ?? '',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              Text(
                u['phone'] ?? '',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (isAdmin)
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AdminScreen(token: token)),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFec4899),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'پنل مدیریت',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('token');
            if (!context.mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text(
            'خروج از حساب',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}