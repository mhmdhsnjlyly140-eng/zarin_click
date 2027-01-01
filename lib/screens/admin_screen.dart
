
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminScreen extends StatefulWidget {
  final String token;

  const AdminScreen({super.key, required this.token});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool loading = true;
  Map<String, dynamic> data = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await ApiService.getAdminData(widget.token);
      if (!mounted) return;

      if (result['success'] == true) {
        setState(() => data = result);
      } else {
        message(result['message']?.toString() ?? 'دریافت اطلاعات ناموفق بود');
      }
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
    final sections = [
      AdminItem(
        'ثبت تبلیغ',
        Icons.add_box_outlined,
        'createAdminAd',
      ),
      AdminItem(
        'مدیریت واریزها',
        Icons.account_balance,
        'getDeposits',
      ),
      AdminItem(
        'مدیریت برداشت‌ها',
        Icons.payments_outlined,
        'getWithdrawals',
      ),
      AdminItem(
        'تیکت‌ها',
        Icons.support_agent,
        'getTickets',
      ),
      AdminItem(
        'کاربران',
        Icons.people_outline,
        'getUsers',
      ),
      AdminItem(
        'تبلیغات',
        Icons.campaign_outlined,
        'getAds',
      ),
      AdminItem(
        'ارسال اعلان',
        Icons.notifications_active_outlined,
        'createAnnouncement',
      ),
    ];

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'پنل مدیریت',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14243A),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: load,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF14243A),
                borderRadius: BorderRadius.circular(18),
              ),
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'خلاصه مدیریت',
                          style: TextStyle(
                            color: Color(0xFFFFC857),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        summary(
                          'تعداد کاربران',
                          data['usersCount'] ?? 0,
                        ),
                        summary(
                          'تبلیغات فعال',
                          data['activeAdsCount'] ?? 0,
                        ),
                        summary(
                          'درخواست‌های واریز',
                          data['pendingDepositsCount'] ?? 0,
                        ),
                        summary(
                          'درخواست‌های برداشت',
                          data['pendingWithdrawalsCount'] ?? 0,
                        ),
                        summary(
                          'تیکت‌های باز',
                          data['openTicketsCount'] ?? 0,
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 20),
            const Text(
              'بخش‌های مدیریت',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...sections.map(
              (item) => Card(
                child: ListTile(
                  leading: Icon(item.icon, color: const Color(0xFF14243A)),
                  title: Text(item.title),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminDetailScreen(
                          token: widget.token,
                          item: item,
                        ),
                      ),
                    ).then((_) => load());
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget summary(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminItem {
  final String title;
  final IconData icon;
  final String method;

  AdminItem(this.title, this.icon, this.method);
}

class AdminDetailScreen extends StatefulWidget {
  final String token;
  final AdminItem item;

  const AdminDetailScreen({
    super.key,
    required this.token,
    required this.item,
  });

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  bool loading = true;
  List items = [];

  final title = TextEditingController();
  final description = TextEditingController();
  final imageUrl = TextEditingController();
  final targetUrl = TextEditingController();
  final budget = TextEditingController();
  final messageText = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item.method != 'createAdminAd' &&
        widget.item.method != 'createAnnouncement') {
      load();
    } else {
      loading = false;
    }
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    imageUrl.dispose();
    targetUrl.dispose();
    budget.dispose();
    messageText.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> load() async {
    setState(() => loading = true);

    try {
      final result = await ApiService.call(
        widget.item.method,
        {'token': widget.token},
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final list = result['items'] ??
            result['users'] ??
            result['ads'] ??
            result['tickets'] ??
            result['transactions'] ??
            [];

        setState(() => items = list is List ? list : []);
      } else {
        message(result['message']?.toString() ?? 'دریافت اطلاعات ناموفق بود');
      }
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> performAction(
    String method,
    Map<String, dynamic> args,
  ) async {
    try {
      final result = await ApiService.call(
        method,
        {'token': widget.token, ...args},
      );

      if (!mounted) return;

      message(result['message']?.toString() ?? 'درخواست انجام شد');

      if (result['success'] == true) {
        load();
      }
    } catch (e) {
      if (mounted) message(e.toString());
    }
  }

  Future<void> submitForm() async {
    Map<String, dynamic> args;

    if (widget.item.method == 'createAdminAd') {
      if (title.text.trim().isEmpty ||
          description.text.trim().isEmpty ||
          targetUrl.text.trim().isEmpty ||
          budget.text.trim().isEmpty) {
        message('اطلاعات تبلیغ را کامل کنید');
        return;
      }

      args = {
        'title': title.text.trim(),
        'description': description.text.trim(),
        'imageUrl': imageUrl.text.trim(),
        'adUrl': targetUrl.text.trim(),
        'budget': int.tryParse(budget.text.trim()) ?? 0,
      };
    } else {
      if (title.text.trim().isEmpty ||
          messageText.text.trim().isEmpty) {
        message('عنوان و متن اعلان را وارد کنید');
        return;
      }

      args = {
        'title': title.text.trim(),
        'message': messageText.text.trim(),
      };
    }

    await performAction(widget.item.method, args);
  }

  @override
  Widget build(BuildContext context) {
    final isAd = widget.item.method == 'createAdminAd';
    final isAnnouncement =
        widget.item.method == 'createAnnouncement';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title),
        actions: [
          if (!isAd && !isAnnouncement)
            IconButton(
              onPressed: load,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : isAd || isAnnouncement
              ? buildForm(isAd)
              : buildList(),
    );
  }

  Widget buildForm(bool isAd) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TextField(
          controller: title,
          decoration: InputDecoration(
            labelText: isAd ? 'عنوان تبلیغ' : 'عنوان اعلان',
          ),
        ),
        const SizedBox(height: 12),
        if (isAd) ...[
          TextField(
            controller: description,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'توضیحات تبلیغ',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: imageUrl,
            decoration: const InputDecoration(
              labelText: 'آدرس تصویر',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: targetUrl,
            decoration: const InputDecoration(
              labelText: 'آدرس مقصد',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'بودجه به تومان',
            ),
          ),
        ] else
          TextField(
            controller: messageText,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'متن اعلان',
            ),
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: submitForm,
          child: Text(isAd ? 'ثبت تبلیغ' : 'ارسال اعلان'),
        ),
      ],
    );
  }

  Widget buildList() {
    if (items.isEmpty) {
      return const Center(
        child: Text('موردی برای نمایش وجود ندارد'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        if (item is! Map) {
          return const SizedBox.shrink();
        }

        final id = (item['id'] ?? item['transactionId'] ?? '').toString();

        final itemTitle = item['title'] ??
            item['email'] ??
            item['subject'] ??
            item['type'] ??
            'مورد شماره ${index + 1}';

        final subtitle = item['status'] ??
            item['amount'] ??
            item['description'] ??
            '';

        return Card(
          child: ListTile(
            title: Text(itemTitle.toString()),
            subtitle: Text(subtitle.toString()),
            isThreeLine: false,
            trailing: buildActions(id),
          ),
        );
      },
    );
  }

  Widget buildActions(String id) {
    if (id.isEmpty) return const SizedBox.shrink();

    final method = widget.item.method;

    if (method == 'getDeposits' || method == 'getWithdrawals') {
      return PopupMenuButton<String>(
        onSelected: (value) {
          performAction(
            value,
            {'id': id},
          );
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'approveTransaction',
            child: Text('تأیید'),
          ),
          PopupMenuItem(
            value: 'rejectTransaction',
            child: Text('رد'),
          ),
        ],
      );
    }

    if (method == 'getTickets') {
      return IconButton(
        icon: const Icon(Icons.check_circle_outline),
        onPressed: () {
          performAction(
            'closeTicket',
            {'id': id},
          );
        },
      );
    }

    if (method == 'getAds') {
      return PopupMenuButton<String>(
        onSelected: (value) {
          performAction(value, {'id': id});
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'approveAd',
            child: Text('تأیید تبلیغ'),
          ),
          PopupMenuItem(
            value: 'rejectAd',
            child: Text('رد تبلیغ'),
          ),
          PopupMenuItem(
            value: 'deleteAd',
            child: Text('حذف تبلیغ'),
          ),
        ],
      );
    }

    if (method == 'getUsers') {
      return IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        onPressed: () {
          showDialog(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('حذف کاربر'),
              content: const Text(
                'آیا از حذف کامل این کاربر مطمئن هستید؟',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('لغو'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    performAction(
                      'deleteUser',
                      {'id': id},
                    );
                  },
                  child: const Text('حذف'),
                ),
              ],
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}
