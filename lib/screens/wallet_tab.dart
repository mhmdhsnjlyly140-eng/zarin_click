import 'package:flutter/material.dart';
import '../services/api_service.dart';

class WalletTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;

  const WalletTab({
    super.key,
    required this.data,
    required this.token,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final income = (data['balanceIncome'] ?? 0) as int;
    final charge = (data['balanceCharge'] ?? 0) as int;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'کیف پول من',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        _walletCard(
          'کیف درآمد',
          'فقط برداشت',
          income,
          const Color(0xFF7c3aed),
          const Color(0xFF3b82f6),
        ),
        const SizedBox(height: 12),
        _walletCard(
          'کیف شارژ',
          'فقط واریز',
          charge,
          const Color(0xFF06b6d4),
          const Color(0xFF3b82f6),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => _showDeposit(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF06b6d4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('واریز به کیف شارژ',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => _showWithdraw(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7c3aed),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('برداشت از کیف درآمد',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }

  Widget _walletCard(
    String title,
    String subtitle,
    int amount,
    Color c1,
    Color c2,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c1, c2]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          Text('$amount تومان',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              )),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  void _showDeposit(BuildContext context) {
    final amtCtrl = TextEditingController();
    final codeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141a2e),
        title: const Text('واریز به کیف شارژ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'به کارت 6219861845113371 - مجتبی جلیلی واریز کنید',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'مبلغ (۱۰٬۰۰۰ تا ۵۰۰٬۰۰۰)'),
            ),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(hintText: 'کد پیگیری'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () async {
              final r = await ApiService.call('createDeposit', [
                token,
                int.tryParse(amtCtrl.text) ?? 0,
                codeCtrl.text.trim(),
              ]);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(r['message'] ?? '')),
              );
              if (r['success'] == true) onRefresh();
            },
            child: const Text('ارسال'),
          ),
        ],
      ),
    );
  }

  void _showWithdraw(BuildContext context) {
    final amtCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141a2e),
        title: const Text('برداشت از کیف درآمد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '۱۰٪ کارمزد کسر می‌شود',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'مبلغ (۵۰٬۰۰۰ تا ۵۰۰٬۰۰۰)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () async {
              final r = await ApiService.call(
                'createWithdraw',
                [token, int.tryParse(amtCtrl.text) ?? 0],
              );
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(r['message'] ?? '')),
              );
              if (r['success'] == true) onRefresh();
            },
            child: const Text('ارسال'),
          ),
        ],
      ),
    );
  }
}