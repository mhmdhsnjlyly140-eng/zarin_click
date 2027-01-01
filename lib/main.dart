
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
          seedColor: const Color(0xFFFFB300),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // شناسه اپلیکیشن ادیوری
  static const String appId =
      '218fa24b-e5dd-4e95-a9ef-d413433a33fc';

  // شناسه جایگاه تبلیغ بنری
  static const String bannerPlacementId =
      '7c11f7c1-3e53-4af3-9cb1-40ce20eb96d8';

  String adStatus = 'در حال آماده‌سازی تبلیغ...';

  int buttonCount = 0;

  @override
  void initState() {
    super.initState();

    initializeAdivery();
  }

  void initializeAdivery() {
    AdiveryPlugin.initialize(appId);

    AdiveryPlugin.setLoggingEnabled(true);

    if (mounted) {
      setState(() {
        adStatus = 'درخواست نمایش تبلیغ ارسال شد';
      });
    }
  }

  void updateAdStatus(String status) {
    if (!mounted) return;

    setState(() {
      adStatus = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        title: const Text(
          'زرین کلیک',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.amber,
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                const Icon(
                  Icons.campaign,
                  size: 65,
                  color: Colors.amber,
                ),

                const SizedBox(height: 15),

                const Text(
                  'تبلیغات ادیوری',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                // محل نمایش تبلیغ
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(
                    minHeight: 90,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.amber,
                    ),
                  ),

                  child: Column(
                    children: [

                      const Text(
                        'تبلیغ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: BannerAd(
                          bannerPlacementId,
                          BannerAdSize.BANNER,

                          onAdLoaded: (ad) {
                            updateAdStatus(
                              'تبلیغ با موفقیت بارگذاری شد',
                            );
                          },

                          onAdClicked: (ad) {
                            debugPrint(
                              'Adivery banner clicked',
                            );
                          },

                          onError: (ad, error) {
                            updateAdStatus(
                              'خطا در بارگذاری تبلیغ',
                            );

                            debugPrint(
                              'Adivery error: $error',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  adStatus,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 30),

                // دکمه معمولی برنامه
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        buttonCount++;
                      });
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: const Text(
                      'دکمه من',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  'تعداد کلیک روی دکمه: $buttonCount',
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
