import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const String WEB_APP_URL = 'https://script.google.com/macros/s/XXXXX/exec';
const String ADMIN_EMAIL = 'mhmdhsnjlyly140@gmail.com';
const String REWARDED_AD_UNIT_ID = 'ca-app-pub-3940256099942544/5224354917';

Future<Map<String, dynamic>> api(String method, List<dynamic> args) async {
  final res = await http.post(
    Uri.parse(WEB_APP_URL),
    headers: {'Content-Type': 'text/plain'},
    body: jsonEncode({'method': method, 'args': args}),
  );
  return jsonDecode(res.body);
}

extension IntLocale on int {
  String toLocaleString() {
    final s = toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const ZarinClickApp());
}

class ZarinClickApp extends StatelessWidget {
  const ZarinClickApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'زرین کلیک',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070b18),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7c3aed),
          secondary: Color(0xFF06b6d4),
          surface: Color(0xFF141a2e),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// ============ SPLASH ============
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _check();
  }
  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => token != null ? MainScreen(token: token) : const AuthScreen(),
    ));
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('✦ زرین کلیک', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFFa78bfa))),
              SizedBox(height: 20),
              CircularProgressIndicator(color: Color(0xFF7c3aed)),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ AUTH ============
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool loading = false;
  String msg = '';
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final fnCtrl = TextEditingController();
  final lnCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final birthCtrl = TextEditingController();

  Future<void> submit() async {
    setState(() { loading = true; msg = ''; });
    try {
      Map<String, dynamic> r;
      if (isLogin) {
        r = await api('loginUser', [emailCtrl.text.trim(), passCtrl.text]);
      } else {
        r = await api('registerUser', [emailCtrl.text.trim(), passCtrl.text, fnCtrl.text.trim(), lnCtrl.text.trim(), phoneCtrl.text.trim(), birthCtrl.text.trim()]);
      }
      if (r['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', r['token']);
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainScreen(token: r['token'])));
      } else {
        setState(() => msg = r['message'] ?? 'خطا');
      }
    } catch (e) {
      setState(() => msg = 'خطای شبکه: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Text('✦ زرین کلیک', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFFa78bfa))),
                const Text('پلتفرم تبلیغات و کسب درآمد', style: TextStyle(color: Colors.white60)),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      Text(isLogin ? 'ورود به حساب' : 'ایجاد حساب کاربری', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      _field('ایمیل', emailCtrl, keyboard: TextInputType.emailAddress),
                      _field('رمز عبور (۸ رقم)', passCtrl, obscure: true, keyboard: TextInputType.number),
                      if (!isLogin) ...[
                        _field('نام', fnCtrl),
                        _field('نام خانوادگی', lnCtrl),
                        _field('شماره تلفن', phoneCtrl, keyboard: TextInputType.phone),
                        _field('تاریخ تولد', birthCtrl),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: loading ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7c3aed),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: loading ? const CircularProgressIndicator(color: Colors.white) : Text(isLogin ? 'ورود' : 'ثبت نام', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg, style: const TextStyle(color: Colors.orange))),
                      TextButton(
                        onPressed: () => setState(() { isLogin = !isLogin; msg = ''; }),
                        child: Text(isLogin ? 'حساب نداری؟ ثبت‌نام کن' : 'قبلاً ثبت‌نام کردی؟ وارد شو', style: const TextStyle(color: Color(0xFF06b6d4))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool obscure = false, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label,
          filled: true,
          fillColor: const Color(0xFF1c2238),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

// ============ MAIN ============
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
    try {
      final r = await api('getAppData', [widget.token]);
      if (r['success'] == true) {
        setState(() => data = r);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('token');
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      }
    } catch (e) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading || data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final pages = [
      HomeTab(data: data!, token: widget.token, onRefresh: load),
      WalletTab(data: data!, token: widget.token, onRefresh: load),
      AdvertiseTab(data: data!, token: widget.token, onRefresh: load),
      ProfileTab(data: data!, token: widget.token, onRefresh: load),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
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
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'کیف پول'),
            BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'ثبت تبلیغ'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'پروفایل'),
          ],
        ),
      ),
    );
  }
}

// ============ HOME ============
class HomeTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;
  const HomeTab({super.key, required this.data, required this.token, required this.onRefresh});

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
              const Text('✦ زرین کلیک', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFa78bfa))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(10)),
                child: Text('موجودی: ${(data['balanceIncome'] ?? 0).toInt().toLocaleString()} ت', style: const TextStyle(color: Color(0xFF06b6d4), fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خوش آمدید، ${u['firstName'] ?? 'کاربر'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('تبلیغات فعال را مشاهده کنید و پاداش بگیرید.', style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('تبلیغات ادیوری 🎬', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF06b6d4))),
          const SizedBox(height: 10),
          if (rads.isEmpty)
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)), child: const Text('تبلیغ ادیوری فعالی نیست.', style: TextStyle(color: Colors.white60)))
          else
            ...rads.map((a) => _RewardedCard(ad: a, token: token, onRefresh: onRefresh)),
          const SizedBox(height: 20),
          const Text('تبلیغات کلیکی 💰', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF7c3aed))),
          const SizedBox(height: 10),
          if (ads.isEmpty)
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)), child: const Text('تبلیغ فعالی نیست.', style: TextStyle(color: Colors.white60)))
          else
            ...ads.map((a) => _AdCard(ad: a, token: token, onRefresh: onRefresh)),
        ],
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  final Map<String, dynamic> ad;
  final String token;
  final VoidCallback onRefresh;
  const _AdCard({required this.ad, required this.token, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final clicks = (ad['myClicksToday'] ?? 0) as int;
    final max = (ad['maxClicksPerDay'] ?? 5) as int;
    final full = clicks >= max;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(ad['image'] ?? '', height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 180, color: const Color(0xFF1c2238))),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(ad['title'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF06b6d4)))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFF06b6d4).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: Text('+${(ad['clickPrice'] ?? 0).toInt().toLocaleString()} ت', style: const TextStyle(color: Color(0xFF06b6d4), fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(ad['description'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF1c2238), borderRadius: BorderRadius.circular(8)),
                  child: Text('$clicks/$max امروز', style: TextStyle(color: full ? Colors.red : Colors.white60, fontSize: 11)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: full ? null : () async {
                      final r = await api('claimClick', [token, ad['id']]);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r['message'] ?? '')));
                      if (r['success'] == true) onRefresh();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7c3aed), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: Text(full ? 'سهمیه امروز پر شد' : 'دریافت پاداش', style: const TextStyle(fontWeight: FontWeight.w800)),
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
  const _RewardedCard({required this.ad, required this.token, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final clicks = (ad['myClicksToday'] ?? 0) as int;
    final full = clicks >= 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                Image.network(ad['image'] ?? '', height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 180, color: const Color(0xFF1c2238))),
                Positioned(
                  top: 10, right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFec4899), borderRadius: BorderRadius.circular(20)),
                    child: Text('${ad['duration']} ثانیه', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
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
                    Expanded(child: Text(ad['title'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF06b6d4)))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFec4899).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: Text('+${(ad['reward'] ?? 0).toInt().toLocaleString()} ت', style: const TextStyle(color: Color(0xFFec4899), fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(ad['description'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: full ? null : () => _openRewarded(context),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFec4899), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: Text(full ? 'قبلاً پاداش گرفته‌اید' : 'تماشا و دریافت پاداش', style: const TextStyle(fontWeight: FontWeight.w800)),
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => RewardedAdModal(ad: ad, token: token, onRefresh: onRefresh),
    );
  }
}

// ============ REWARDED AD MODAL (AdMob + fallback timer) ============
class RewardedAdModal extends StatefulWidget {
  final Map<String, dynamic> ad;
  final String token;
  final VoidCallback onRefresh;
  const RewardedAdModal({super.key, required this.ad, required this.token, required this.onRefresh});

  @override
  State<RewardedAdModal> createState() => _RewardedAdModalState();
}

class _RewardedAdModalState extends State<RewardedAdModal> {
  RewardedAd? _rewardedAd;
  bool _loadingAd = true;
  bool _adFailed = false;
  int _remaining = 0;
  bool _timerMode = false;
  bool _done = false;
  bool _claiming = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    RewardedAd.load(
      adUnitId: REWARDED_AD_UNIT_ID,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) { ad.dispose(); return; }
          setState(() {
            _rewardedAd = ad;
            _loadingAd = false;
          });
        },
        onAdFailedToLoad: (error) {
          if (!mounted) return;
          // fallback to timer mode
          setState(() {
            _loadingAd = false;
            _adFailed = true;
            _timerMode = true;
            _remaining = (widget.ad['duration'] ?? 30) as int;
          });
          _startTimer();
        },
      ),
    );
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_remaining > 1) {
        setState(() => _remaining--);
        _startTimer();
      } else {
        setState(() { _remaining = 0; _done = true; });
      }
    });
  }

  void _showAdNow() {
    if (_rewardedAd == null) {
      // start timer
      setState(() {
        _timerMode = true;
        _remaining = (widget.ad['duration'] ?? 30) as int;
      });
      _startTimer();
      return;
    }
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!mounted) return;
        setState(() => _done = true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!mounted) return;
        setState(() {
          _timerMode = true;
          _remaining = (widget.ad['duration'] ?? 30) as int;
        });
        _startTimer();
      },
    );
    _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
      if (!mounted) return;
      setState(() => _done = true);
    });
  }

  Future<void> _claim() async {
    setState(() => _claiming = true);
    final r = await api('claimRewardedAd', [widget.token, widget.ad['id']]);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r['message'] ?? '')));
    if (r['success'] == true) widget.onRefresh();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: const Color(0xFF141a2e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.ad['title'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF06b6d4))),
              const SizedBox(height: 10),
              if (_loadingAd)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(color: Color(0xFF7c3aed)),
                )
              else if (!_timerMode && !_done)
                Column(
                  children: [
                    const Text('آماده نمایش تبلیغ', style: TextStyle(color: Colors.white60)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _showAdNow,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFec4899), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        child: const Text('تماشای تبلیغ', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('انصراف', style: TextStyle(color: Colors.white60)),
                    ),
                  ],
                )
              else if (_timerMode && !_done)
                Column(
                  children: [
                    Text('$_remaining', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: Color(0xFF7c3aed))),
                    const Text('لطفاً تا پایان زمان صبر کنید...', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                )
              else
                Column(
                  children: [
                    const Text('✓ تماشا کامل شد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.green)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _claiming ? null : _claim,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7c3aed), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        child: _claiming
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text('دریافت ${(widget.ad['reward'] ?? 0).toInt().toLocaleString()} تومان', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ WALLET ============
class WalletTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;
  const WalletTab({super.key, required this.data, required this.token, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final income = (data['balanceIncome'] ?? 0) as int;
    final charge = (data['balanceCharge'] ?? 0) as int;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('کیف پول من', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        _walletCard('کیف درآمد', 'فقط برداشت', income, const Color(0xFF7c3aed), const Color(0xFF3b82f6)),
        const SizedBox(height: 12),
        _walletCard('کیف شارژ', 'فقط واریز', charge, const Color(0xFF06b6d4), const Color(0xFF3b82f6)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => _showDeposit(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF06b6d4), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Text('واریز به کیف شارژ', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => _showWithdraw(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7c3aed), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Text('برداشت از کیف درآمد', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }

  Widget _walletCard(String title, String subtitle, int amount, Color c1, Color c2) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [c1, c2]), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          Text('${amount.toLocaleString()} تومان', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  void _showDeposit(BuildContext context) {
    final amtCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: const Color(0xFF141a2e),
        title: const Text('واریز به کیف شارژ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('به کارت 6219861845113371 - مجتبی جلیلی واریز کنید', style: TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 10),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'مبلغ (۱۰٬۰۰۰ تا ۵۰۰٬۰۰۰)')),
            TextField(controller: codeCtrl, decoration: const InputDecoration(hintText: 'کد پیگیری')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(onPressed: () async {
            final r = await api('createDeposit', [token, int.tryParse(amtCtrl.text) ?? 0, codeCtrl.text.trim()]);
            if (!context.mounted) return;
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r['message'] ?? '')));
            if (r['success'] == true) onRefresh();
          }, child: const Text('ارسال')),
        ],
      ),
    ));
  }

  void _showWithdraw(BuildContext context) {
    final amtCtrl = TextEditingController();
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: const Color(0xFF141a2e),
        title: const Text('برداشت از کیف درآمد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('۱۰٪ کارمزد کسر می‌شود', style: TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 10),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'مبلغ (۵۰٬۰۰۰ تا ۵۰۰٬۰۰۰)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(onPressed: () async {
            final r = await api('createWithdraw', [token, int.tryParse(amtCtrl.text) ?? 0]);
            if (!context.mounted) return;
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r['message'] ?? '')));
            if (r['success'] == true) onRefresh();
          }, child: const Text('ارسال')),
        ],
      ),
    ));
  }
}

// ============ ADVERTISE ============
class AdvertiseTab extends StatefulWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;
  const AdvertiseTab({super.key, required this.data, required this.token, required this.onRefresh});

  @override
  State<AdvertiseTab> createState() => _AdvertiseTabState();
}

class _AdvertiseTabState extends State<AdvertiseTab> {
  String adType = 'click';
  String? imageBase64;
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final urlCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final budgetCtrl = TextEditingController();
  final durationCtrl = TextEditingController(text: '30');

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => imageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}');
  }

  Future<void> submit() async {
    if (imageBase64 == null) { _toast('تصویر را انتخاب کنید'); return; }
    if (titleCtrl.text.trim().isEmpty) { _toast('عنوان را وارد کنید'); return; }
    if (descCtrl.text.trim().isEmpty) { _toast('توضیحات را وارد کنید'); return; }
    Map<String, dynamic> r;
    if (adType == 'click') {
      r = await api('createAd', [widget.token, {
        'title': titleCtrl.text.trim(), 'description': descCtrl.text.trim(),
        'image': imageBase64, 'adUrl': urlCtrl.text.trim(),
        'clickPrice': int.tryParse(priceCtrl.text) ?? 0, 'budget': int.tryParse(budgetCtrl.text) ?? 0
      }]);
    } else {
      r = await api('createRewardedAd', [widget.token, {
        'title': titleCtrl.text.trim(), 'description': descCtrl.text.trim(),
        'image': imageBase64, 'adUrl': urlCtrl.text.trim(),
        'reward': int.tryParse(priceCtrl.text) ?? 0,
        'duration': int.tryParse(durationCtrl.text) ?? 30,
        'budget': int.tryParse(budgetCtrl.text) ?? 0
      }]);
    }
    _toast(r['message'] ?? '');
    if (r['success'] == true) {
      titleCtrl.clear(); descCtrl.clear(); urlCtrl.clear(); priceCtrl.clear(); budgetCtrl.clear();
      setState(() => imageBase64 = null);
      widget.onRefresh();
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ثبت تبلیغ جدید', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _typeBtn('کلیکی', 'click')),
            const SizedBox(width: 8),
            Expanded(child: _typeBtn('ادیوری', 'rewarded')),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: pickImage, child: Text(imageBase64 == null ? 'انتخاب تصویر' : '✓ تصویر انتخاب شد')),
        _field('عنوان', titleCtrl),
        _field('توضیحات', descCtrl, maxLines: 3),
        _field('لینک مقصد (اختیاری)', urlCtrl),
        _field(adType == 'click' ? 'پاداش هر کلیک (تومان)' : 'پاداش تماشا (حداقل ۵۰۰)', priceCtrl, number: true),
        if (adType == 'rewarded') _field('مدت زمان (ثانیه، ۵ تا ۱۲۰)', durationCtrl, number: true),
        _field('تعداد نمایش', budgetCtrl, number: true),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7c3aed), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Text('ارسال برای بررسی', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }

  Widget _typeBtn(String label, String val) {
    final active = adType == val;
    return GestureDetector(
      onTap: () => setState(() => adType = val),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF7c3aed) : const Color(0xFF141a2e),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: active ? Colors.white : Colors.white60))),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {int maxLines = 1, bool number = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label, filled: true, fillColor: const Color(0xFF1c2238),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

// ============ PROFILE ============
class ProfileTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final String token;
  final VoidCallback onRefresh;
  const ProfileTab({super.key, required this.data, required this.token, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final u = data['user'];
    final isAdmin = data['isAdmin'] == true;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('پروفایل من', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${u['firstName'] ?? ''} ${u['lastName'] ?? ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(u['email'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              Text(u['phone'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (isAdmin)
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminScreen(token: token))),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFec4899), padding: const EdgeInsets.symmetric(vertical: 14)),
            child: const Text('پنل مدیریت', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('token');
            if (!context.mounted) return;
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
          child: const Text('خروج از حساب', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

// ============ ADMIN ============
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
    final s = await api('getStats', []);
    final b = await api('adminGetBalance', [widget.token]);
    final u = await api('adminGetUsers', [widget.token]);
    final q = await api('adminGetQueue', [widget.token]);
    setState(() {
      stats = s;
      balance = b;
      users = (u['users'] as List?) ?? [];
      queue = (q['queue'] as List?) ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پنل مدیریت'), backgroundColor: const Color(0xFF141a2e)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (stats != null) _card('آمار کلی', [
              Text('کاربران فعال: ${stats!['activeUsers']} / ${stats!['maxUsers']}'),
              Text('صف انتظار: ${stats!['queueLength']} نفر'),
            ]),
            if (balance != null) _card('موجودی ادمین', [
              Text('${(balance!['balance'] ?? 0).toInt().toLocaleString()} تومان', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF06b6d4))),
            ]),
            _card('کاربران', users.map((u) => ListTile(
              title: Text('${u['firstName']} ${u['lastName']}'),
              subtitle: Text('${u['email']} - ${u['status']}'),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                await api('adminDeleteUser', [widget.token, u['id']]);
                load();
              }),
            )).toList()),
            _card('صف انتظار', queue.isEmpty ? [const Text('خالی')] : queue.map((q) => ListTile(
              title: Text(q['email'] ?? ''),
              subtitle: Text(q['queuedAt'] ?? ''),
            )).toList()),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF141a2e), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF06b6d4))),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}