
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class WalletTab extends StatefulWidget {
  final String token;

  const WalletTab({super.key, required this.token});

  @override
  State<WalletTab> createState() => _WalletTabState();
}

class _WalletTabState extends State<WalletTab> {
  bool loading = true;
  Map<String, dynamic> profile = {};

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final result = await ApiService.getAppData(widget.token);
      if (mounted && result['success'] == true) {
        setState(() => profile = result);
      }
    } catch (_) {
      if (mounted) showMessage('دریافت اطلاعات کیف پول ناموفق بود');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  int number(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String money(dynamic value) {
    return '${number(value)} تومان';
  }

  Widget walletCard(String title, dynamic amount, IconData icon,
      String description) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14243A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFC857), size: 35),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  money(amount),
                  style: const TextStyle(
                    color: Color(0xFFFFC857),
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income = profile['balanceIncome'] ?? 0;
    final charge = profile['balanceCharge'] ?? 0;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'کیف پول من',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14243A),
              ),
            ),
            const SizedBox(height: 20),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              walletCard(
                'کیف درآمد',
                income,
                Icons.trending_up,
                'فقط برای برداشت وجه',
              ),
              const SizedBox(height: 15),
              walletCard(
                'کیف خرید',
                charge,
                Icons.shopping_bag_outlined,
                'برای خرید طرح و ثبت تبلیغ',
              ),
            ],
            const SizedBox(height: 22),
            actionButton(
              'افزایش موجودی کیف خرید',
              Icons.add_card,
              () => openDeposit(context),
            ),
            actionButton(
              'درخواست برداشت از کیف درآمد',
              Icons.payments_outlined,
              () => openWithdraw(context),
            ),
            actionButton(
              'تاریخچه تراکنش‌ها',
              Icons.history,
              () => openHistory(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButton(String title, IconData icon, VoidCallback action) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF14243A)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15),
        onTap: action,
      ),
    );
  }

  void openDeposit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DepositScreen(token: widget.token),
      ),
    ).then((_) => refresh());
  }

  void openWithdraw(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WithdrawScreen(token: widget.token),
      ),
    ).then((_) => refresh());
  }

  void openHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(token: widget.token),
      ),
    );
  }
}

class DepositScreen extends StatefulWidget {
  final String token;

  const DepositScreen({super.key, required this.token});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final amount = TextEditingController();
  final tracking = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    final value = int.tryParse(amount.text.trim());

    if (value == null || value <= 0 || tracking.text.trim().isEmpty) {
      message('مبلغ و کد رهگیری معتبر وارد کنید');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.createDeposit(
        token: widget.token,
        amount: value,
        trackingCode: tracking.text.trim(),
      );

      if (!mounted) return;

      message(
        result['message']?.toString() ??
            (result['success'] == true
                ? 'درخواست واریز ثبت شد'
                : 'ثبت درخواست ناموفق بود'),
      );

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
      appBar: AppBar(title: const Text('افزایش موجودی')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('اطلاعات واریز',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text('شماره کارت مدیر: در انتظار تنظیم در سرور'),
                  Text('نام صاحب کارت: در انتظار تنظیم در سرور'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'مبلغ واریز به تومان',
              prefixIcon: Icon(Icons.money),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: tracking,
            decoration: const InputDecoration(
              labelText: 'کد رهگیری پرداخت',
              prefixIcon: Icon(Icons.receipt_long),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const CircularProgressIndicator()
                : const Text('ثبت درخواست واریز'),
          ),
        ],
      ),
    );
  }
}

class WithdrawScreen extends StatefulWidget {
  final String token;

  const WithdrawScreen({super.key, required this.token});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final amount = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    final value = int.tryParse(amount.text.trim());

    if (value == null || value <= 0) {
      message('مبلغ برداشت معتبر وارد کنید');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.createWithdraw(
        token: widget.token,
        amount: value,
      );

      if (!mounted) return;

      message(
        result['message']?.toString() ??
            (result['success'] == true
                ? 'درخواست برداشت ثبت شد'
                : 'درخواست برداشت ناموفق بود'),
      );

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
      appBar: AppBar(title: const Text('درخواست برداشت')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'برداشت فقط از کیف درآمد انجام می‌شود. '
                'شماره کارت باید قبلاً در پروفایل ثبت شده باشد.',
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'مبلغ برداشت به تومان',
              prefixIcon: Icon(Icons.money),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const CircularProgressIndicator()
                : const Text('ثبت درخواست برداشت'),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  final String token;

  const HistoryScreen({super.key, required this.token});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool loading = true;
  List transactions = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await ApiService.getAppData(widget.token);
      if (mounted && result['success'] == true) {
        final items = result['transactions'];
        setState(() {
          transactions = items is List ? items : [];
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('دریافت تاریخچه ناموفق بود')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تاریخچه تراکنش‌ها')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : transactions.isEmpty
              ? const Center(child: Text('تراکنشی ثبت نشده است'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final item = transactions[index];
                    if (item is! Map) return const SizedBox.shrink();

                    return Card(
                      child: ListTile(
                        title: Text(
                          (item['type'] ?? 'تراکنش').toString(),
                        ),
                        subtitle: Text(
                          (item['status'] ?? 'نامشخص').toString(),
                        ),
                        trailing: Text(
                          '${item['amount'] ?? 0} تومان',
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
