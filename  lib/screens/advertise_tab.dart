
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdvertiseTab extends StatefulWidget {
  final String token;

  const AdvertiseTab({super.key, required this.token});

  @override
  State<AdvertiseTab> createState() => _AdvertiseTabState();
}

class _AdvertiseTabState extends State<AdvertiseTab> {
  final title = TextEditingController();
  final description = TextEditingController();
  final imageUrl = TextEditingController();
  final targetUrl = TextEditingController();
  final budget = TextEditingController();

  bool loading = false;

  void message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> submit() async {
    final amount = int.tryParse(budget.text.trim());

    if (title.text.trim().isEmpty ||
        description.text.trim().isEmpty ||
        targetUrl.text.trim().isEmpty ||
        amount == null ||
        amount <= 0) {
      message('اطلاعات تبلیغ را کامل وارد کنید');
      return;
    }

    final uri = Uri.tryParse(targetUrl.text.trim());
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      message('آدرس مقصد معتبر نیست');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.call('createAd', {
        'token': widget.token,
        'title': title.text.trim(),
        'description': description.text.trim(),
        'imageUrl': imageUrl.text.trim(),
        'adUrl': targetUrl.text.trim(),
        'budget': amount,
      });

      if (!mounted) return;

      message(
        result['message']?.toString() ??
            (result['success'] == true
                ? 'تبلیغ ثبت شد و در انتظار بررسی است'
                : 'ثبت تبلیغ ناموفق بود'),
      );

      if (result['success'] == true) {
        title.clear();
        description.clear();
        imageUrl.clear();
        targetUrl.clear();
        budget.clear();
      }
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          const Text(
            'تبلیغات من',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14243A),
            ),
          ),
          const SizedBox(height: 15),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'برای ثبت تبلیغ، مشخصات آن را وارد کنید. '
                'تبلیغ پس از بررسی مدیریت منتشر می‌شود.',
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: title,
            decoration: const InputDecoration(
              labelText: 'عنوان تبلیغ',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: description,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'توضیحات تبلیغ',
              prefixIcon: Icon(Icons.description),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: imageUrl,
            decoration: const InputDecoration(
              labelText: 'آدرس تصویر تبلیغ',
              prefixIcon: Icon(Icons.image),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: targetUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'آدرس مقصد تبلیغ',
              prefixIcon: Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'بودجه تبلیغ به تومان',
              prefixIcon: Icon(Icons.account_balance_wallet),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: loading ? null : submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('ثبت تبلیغ'),
            ),
          ),
        ],
      ),
    );
  }
}
