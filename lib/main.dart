import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'adivery_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AdiveryService.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const TradeEmpireApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  int coins = 0;
  void addCoins(int amount) {
    coins += amount;
    notifyListeners();
  }
}

class TradeEmpireApp extends StatelessWidget {
  const TradeEmpireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'امپراتوری تجارت',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0a0e1a),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7c3aed),
          secondary: Color(0xFF06b6d4),
          surface: Color(0xFF141a2e),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('امپراتوری تجارت'),
        backgroundColor: const Color(0xFF141a2e),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.monetization_on, size: 80, color: Color(0xFFeab308)),
            const SizedBox(height: 16),
            Text(
              'سکه‌های شما: ${appState.coins}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                AdiveryService.showRewarded(
                  onRewarded: (rewarded) {
                    if (rewarded) {
                      appState.addCoins(100);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('۱۰۰ سکه دریافت کردید!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تبلیغ کامل تماشا نشد.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                );
              },
              icon: const Icon(Icons.play_circle),
              label: const Text('تماشای تبلیغ و دریافت ۱۰۰ سکه'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7c3aed),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}