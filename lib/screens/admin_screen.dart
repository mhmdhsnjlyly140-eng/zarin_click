import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminScreen extends StatefulWidget {
  final String token;
  const AdminScreen({super.key, required this.token});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  Map<String, dynamic>? stats;
  Map<String, dynamic>? balance;
  List<dynamic> users = [];
  List<dynamic> queue = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final s = await ApiService.call('getStats', []);
    final b = await ApiService.call('adminGetBalance', [widget.token]);
    final u = await ApiService.call('adminGetUsers', [widget.token]);
    final q = await ApiService.call('adminGetQueue', [widget.token]);

    setState(() {
      stats = s;
      balance = b;
      users = (u['users'] as List?) ?? [];
      queue = (q['queue'] as List?) ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('پنل مدیریت'),
        backgroundColor: const Color(0xFF141a2e),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (stats != null)
            _card('آمار کلی', [
              Text('کاربران فعال: ${stats!['activeUsers']} / ${stats!['maxUsers']}'),
              Text('صف انتظار: ${stats!['queueLength']} نفر'),
            ]),
          if (balance != null)
            _card('موجودی ادمین', [
              Text(
                '${(balance!['balance'] ?? 0)} تومان',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF06b6d4),
                ),
              ),
            ]),
          _card(
            'کاربران',
            users
                .map((u) => ListTile(
                      title: Text('${u['firstName']} ${u['lastName']}'),
                      subtitle: Text('${u['email']} - ${u['status']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await ApiService.call(
                            'adminDeleteUser',
                            [widget.token, u['id']],
                          );
                          load();
                        },
                      ),
                    ))
                .toList(),
          ),
          _card(
            'صف انتظار',
            queue.isEmpty
                ? [const Text('خالی')]
                : queue
                    .map((q) => ListTile(
                          title: Text(q['email'] ?? ''),
                          subtitle: Text(q['queuedAt'] ?? ''),
                        ))
                    .toList(),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141a2e),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF06b6d4),
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}