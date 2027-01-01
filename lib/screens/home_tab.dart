import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/adivery_service.dart';

class HomeTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;

  const HomeTab({
    super.key,
    required this.data,
    required this.token,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final u = data['user'];
    final ads = (data['ads'] as List?) ?? [];
    final rads = (data['rewardedAds'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text(
                '✦ زرین کلیک',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFa78bfa),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF141a2e),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'موجودی: ${(data['balanceIncome'] ?? 0)} ت',
                  style: const TextStyle(
                      color: Color(0xFF06b6d4), fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                  'خوش آمدید، ${u['firstName'] ?? 'کاربر'}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'تبلیغات فعال را مشاهده کنید و پاداش بگیرید.',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'تبلیغات ادیوری 🎬',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF06b6d4),
            ),
          ),
          const SizedBox(height: 10),
          if (rads.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF141a2e),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'تبلیغ ادیوری فعالی نیست.',
                style: TextStyle(color: Colors.white60),
              ),
            )
          else
            ...rads.map((a) => _RewardedCard(
                ad: a, token: token, onRefresh: onRefresh)),
          const SizedBox(height: 20),
          const Text(
            'تبلیغات کلیکی 💰',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF7c3aed),
            ),
          ),
          const SizedBox(height: 10),
          if (ads.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF141a2e),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'تبلیغ فعالی نیست.',
                style: TextStyle(color: Colors.white60),
              ),
            )
          else
            ...ads.map((a) =>
                _AdCard(ad: a, token: token, onRefresh: onRefresh)),
        ],
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  final Map<String, dynamic> ad;
  final String token;
  final VoidCallback onRefresh;

  const _AdCard({
    required this.ad,
    required this.token,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final clicks = (ad['myClicksToday'] ?? 0) as int;
    final max = (ad['maxClicksPerDay'] ?? 5) as int;
    final full = clicks >= max;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF141a2e),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              ad['image'] ?? '',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 180,
                color: const Color(0xFF1c2238),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ad['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF06b6d4),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF06b6d4).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '+${ad['clickPrice'] ?? 0} ت',
                        style: const TextStyle(
                          color: Color(0xFF06b6d4),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ad['description'] ?? '',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1c2238),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$clicks/$max امروز',
                    style: TextStyle(
                      color: full ? Colors.red : Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: full
                        ? null
                        : () async {
                            final r = await ApiService.call(
                              'claimClick',
                              [token, ad['id']],
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(r['message'] ?? '')),
                            );
                            if (r['success'] == true) onRefresh();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7c3aed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      full ? 'سهمیه امروز پر شد' : 'دریافت پاداش',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardedCard extends StatelessWidget {
  final Map<String, dynamic> ad;
  final String token;
  final VoidCallback onRefresh;

  const _RewardedCard({
    required this.ad,
    required this.token,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final clicks = (ad['myClicksToday'] ?? 0) as int;
    final full = clicks >= 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF141a2e),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                Image.network(
                  ad['image'] ?? '',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: const Color(0xFF1c2238),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFec4899),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${ad['duration']} ثانیه',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ad['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF06b6d4),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFec4899).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '+${ad['reward'] ?? 0} ت',
                        style: const TextStyle(
                          color: Color(0xFFec4899),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ad['description'] ?? '',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: full
                        ? null
                        : () => _openRewarded(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFec4899),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      full ? 'قبلاً پاداش گرفته‌اید' : 'تماشا و دریافت پاداش',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openRewarded(BuildContext context) {
    AdiveryService.showRewarded(
      onResult: (rewarded) async {
        if (!rewarded) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تبلیغ کامل تماشا نشد')),
            );
          }
          return;
        }

        final r = await ApiService.call(
          'claimRewardedAd',
          [token, ad['id']],
        );

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(r['message'] ?? '')),
        );
        if (r['success'] == true) onRefresh();
      },
    );
  }
}