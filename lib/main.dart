
import 'package:flutter/material.dart';
import 'package:adivery/adivery.dart';
import 'package:adivery/adivery_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZarinClickApp());
}

class ZarinClickApp extends StatelessWidget {
  const ZarinClickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'زرین کلیک',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
        ),
      ),
      home: const RewardPage(),
    );
  }
}

class RewardPage extends StatefulWidget {
  const RewardPage({super.key});

  @override
  State<RewardPage> createState() => _RewardPageState();
}

class _RewardPageState extends State<RewardPage> {
  static const String appId =
      '218fa24b-e5dd-4e95-a9ef-d413433a33fc';

  static const String placementId =
      '7c11f7c1-3e53-4af3-9cb1-40ce20eb96d8';

  String status = 'در حال آماده‌سازی ویدئو...';

  bool isBusy = false;
  bool isAdReady = false;

  // فقط شمارنده آزمایشی است؛ کیف پول واقعی نیست.
  int demoRewards = 0;

  @override
  void initState() {
    super.initState();
    initializeAdivery();
  }

  void initializeAdivery() {
    AdiveryPlugin.initialize(appId);
    AdiveryPlugin.setLoggingEnabled(true);

    AdiveryPlugin.addListener(
      onRewardedLoaded: (placement) {
        if (placement != placementId || !mounted) return;

        setState(() {
          isAdReady = true;
          isBusy = false;
          status = 'ویدئو آماده است؛ دکمه را بزن';
        });

        debugPrint('Rewarded ad loaded: $placement');
      },

      onRewardedClosed: (placement, isRewarded) {
        if (placement != placementId || !mounted) return;

        setState(() {
          isBusy = false;
          isAdReady = false;

          if (isRewarded) {
            demoRewards++;
            status = 'تماشای کامل تأیید شد؛ پاداش آزمایشی ثبت شد';
          } else {
            status = 'تماشای کامل تأیید نشد؛ پاداشی ثبت نشد';
          }
        });

        debugPrint('Rewarded closed: $isRewarded');

        // آماده‌سازی تبلیغ بعدی
        AdiveryPlugin.prepareRewardedAd(placementId);
      },

      onError: (placement, error) {
        if (placement != placementId || !mounted) return;

        setState(() {
          isBusy = false;
          isAdReady = false;
          status = 'خطا در تبلیغ؛ دوباره تلاش کن';
        });

        debugPrint('Adivery error: $error');
      },
    );

    // درخواست اولیه ویدئو
    AdiveryPlugin.prepareRewardedAd(placementId);
  }

  Future<void> showRewardedAd() async {
    if (isBusy) return;

    setState(() {
      isBusy = true;
      status = 'در حال بررسی آماده بودن ویدئو...';
    });

    try {
      final bool? loaded =
          await AdiveryPlugin.isLoaded(placementId);

      if (!mounted) return;

      if (loaded == true) {
        setState(() {
          status = 'در حال باز کردن ویدئوی تبلیغاتی...';
        });

        // نمایش تمام‌صفحه تبلیغ جایزه‌ای
        AdiveryPlugin.show(placementId);
      } else {
        setState(() {
          isBusy = false;
          isAdReady = false;
          status = 'ویدئو هنوز آماده نیست؛ کمی صبر کن';
        });

        AdiveryPlugin.prepareRewardedAd(placementId);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isBusy = false;
        status = 'خطا در اجرای تبلیغ';
      });

      debugPrint('Show rewarded error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),

      appBar: AppBar(
        title: const Text(
          'زرین کلیک',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.amber,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.campaign,
                size: 75,
                color: Colors.amber,
              ),

              const SizedBox(height: 25),

              const Text(
                'تبلیغات ویدئویی ادیوری',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'برای تماشای ویدئو و دریافت پاداش آزمایشی دکمه زیر را بزن',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isBusy ? null : showRewardedAd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isBusy
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                          ),
                        )
                      : const Text(
                          'تماشای تبلیغ و دریافت پاداش',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 25),

              Text(
                'پاداش آزمایشی: $demoRewards',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
