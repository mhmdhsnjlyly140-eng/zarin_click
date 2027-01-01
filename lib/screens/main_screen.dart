import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_tab.dart';
import 'wallet_tab.dart';
import 'advertise_tab.dart';
import 'profile_tab.dart';
import 'auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainScreen extends StatefulWidget {
  final String token;
  const MainScreen({super.key, required this.token});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    final r = await ApiService.call('getAppData', [widget.token]);
    if (r['success'] == true) {
      setState(() => data = r);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading || data == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      HomeTab(data: data!, token: widget.token, onRefresh: load),
      WalletTab(data: data!, token: widget.token, onRefresh: load),
      AdvertiseTab(data: data!, token: widget.token, onRefresh: load),
      ProfileTab(data: data!, token: widget.token, onRefresh: load),
    ];

    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFF141a2e),
        selectedItemColor: const Color(0xFF7c3aed),
        unselectedItemColor: Colors.white60,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'خانه'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet), label: 'کیف پول'),
          BottomNavigationBarItem(
              icon: Icon(Icons.campaign), label: 'ثبت تبلیغ'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'پروفایل'),
        ],
      ),
    );
  }
}