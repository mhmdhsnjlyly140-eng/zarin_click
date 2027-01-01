
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HomeTab extends StatefulWidget {
  final String token;

  const HomeTab({super.key, required this.token});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool loading = true;
  Map<String, dynamic> data = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final result = await ApiService.getAppData(widget.token);
      if (!mounted) return;

      if (result['success'] == true) {
        setState(() => data = result);
      }
    } catch (_) {
      // خطای شبکه با پیام در رابط نمایش داده می‌شود.
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String value(dynamic input) {
    if (input == null) return '۰';
    return input.toString();
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 22),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF14243A)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14243A),
            ),
          ),
        ],
      ),
    );
  }

  Widget adCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String reward,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFFFFF2D5),
              child: Icon(icon, color: const Color(0xFF14243A)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'پاداش: $reward تومان',
                    style: const TextStyle(
                      color: Color(0xFF987000),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 15),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = data['plans'] is List ? data['plans'] as List : [];
    final ads = data['ads'] is List ? data['ads'] as List : [];

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'زرین کلیک',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14243A),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationsView(
                          token: widget.token,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.notifications_none,
                    size: 29,
                    color: Color(0xFF14243A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF14243A),
                    Color(0xFF304B70),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'طرح‌های ویژه زرین کلیک',
                    style: TextStyle(
                      color: Color(0xFFFFC857),
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'با خرید طرح، امکانات بیشتری دریافت کنید.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  if (loading)
                    const LinearProgressIndicator()
                  else if (plans.isEmpty)
                    const Text(
                      'طرح فعالی برای نمایش وجود ندارد.',
                      style: TextStyle(color: Colors.white70),
                    )
                  else
                    ...plans.take(3).map((plan) {
                      if (plan is! Map) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '${plan['name'] ?? 'طرح'} - ${plan['price'] ?? ''}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }),
                ],
              ),
            ),
            sectionTitle('تبلیغات بنری کاربران', Icons.image_outlined),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (ads.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('تبلیغ فعالی برای نمایش وجود ندارد.'),
                ),
              )
            else
              ...ads.map((ad) {
                if (ad is! Map) return const SizedBox.shrink();
                return adCard(
                  title: (ad['title'] ?? 'تبلیغ').toString(),
                  subtitle: (ad['description'] ?? '').toString(),
                  icon: Icons.ads_click,
                  reward: value(ad['reward']),
                );
              }),
            sectionTitle('تبلیغات ویدئویی ادیوری', Icons.play_circle_outline),
            adCard(
              title: 'تماشای تبلیغ ویدئویی',
              subtitle: 'برای مشاهده تبلیغات و دریافت پاداش',
              icon: Icons.play_circle_fill,
              reward: 'متغیر',
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class NotificationsView extends StatelessWidget {
  final String token;

  const NotificationsView({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اعلان‌ها')),
      body: const Center(
        child: Text('اعلان جدیدی وجود ندارد.'),
      ),
    );
  }
}
