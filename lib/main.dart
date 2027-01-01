
import 'package:flutter/material.dart';

void main() {
  runApp(const ZarinClickApp());
}

const Color navy = Color(0xFF14243A);
const Color gold = Color(0xFFFFC857);
const Color bg = Color(0xFFF4F6FA);

class ZarinClickApp extends StatelessWidget {
  const ZarinClickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'زرین کلیک',
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        useMaterial3: true,
      ),
      home: const AuthPage(),
    );
  }
}

class AppUser {
  static String firstName = '';
  static String lastName = '';
  static String email = '';
  static String phone = '';
  static String birthday = '';
  static String password = '';
  static String cardNumber = '';
  static String cardOwner = '';
  static bool isAdmin = false;
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool register = false;
  bool obscure = true;

  final email = TextEditingController();
  final password = TextEditingController();
  final first = TextEditingController();
  final last = TextEditingController();
  final phone = TextEditingController();
  final birthday = TextEditingController();

  final String adminEmail = 'mhmdhsnjlyly140@gmail.com';

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    first.dispose();
    last.dispose();
    phone.dispose();
    birthday.dispose();
    super.dispose();
  }

  void submit() {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message(context, 'ایمیل و رمز عبور را وارد کنید');
      return;
    }

    if (register) {
      if (first.text.trim().isEmpty ||
          last.text.trim().isEmpty ||
          phone.text.trim().isEmpty ||
          birthday.text.trim().isEmpty) {
        message(context, 'تمام اطلاعات را وارد کنید');
        return;
      }

      AppUser.firstName = first.text.trim();
      AppUser.lastName = last.text.trim();
      AppUser.phone = phone.text.trim();
      AppUser.birthday = birthday.text.trim();
      AppUser.email = email.text.trim();
      AppUser.password = password.text;
    } else {
      if (AppUser.email != email.text.trim() ||
          AppUser.password != password.text) {
        message(context, 'اطلاعات ورود صحیح نیست');
        return;
      }
    }

    AppUser.isAdmin =
        email.text.trim().toLowerCase() == adminEmail.toLowerCase();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(Icons.ads_click,
                      color: gold, size: 45),
                ),
                const SizedBox(height: 15),
                const Text(
                  'زرین کلیک',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  register ? 'ساخت حساب کاربری' : 'به حساب خود وارد شوید',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),
                if (register) ...[
                  field(first, 'نام', Icons.person),
                  field(last, 'نام خانوادگی', Icons.person_outline),
                  field(phone, 'شماره تلفن', Icons.phone,
                      type: TextInputType.phone),
                  field(birthday, 'تاریخ تولد شمسی', Icons.calendar_month,
                      hint: 'مثلاً ۱۳۸۵/۰۵/۲۰'),
                ],
                field(email, 'ایمیل', Icons.email,
                    type: TextInputType.emailAddress),
                TextField(
                  controller: password,
                  obscureText: obscure,
                  decoration: inputDecoration('رمز عبور', Icons.lock).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => obscure = !obscure),
                      icon: Icon(obscure
                          ? Icons.visibility
                          : Icons.visibility_off),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: gold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: submit,
                    child: Text(
                      register ? 'ثبت نام' : 'ورود',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => register = !register),
                  child: Text(register
                      ? 'قبلاً حساب ساخته‌اید؟ ورود'
                      : 'حساب ندارید؟ ثبت نام کنید'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration inputDecoration(String title, IconData icon,
    {String? hint}) {
  return InputDecoration(
    labelText: title,
    hintText: hint,
    prefixIcon: Icon(icon, color: navy),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}

Widget field(
  TextEditingController controller,
  String title,
  IconData icon, {
  TextInputType type = TextInputType.text,
  String? hint,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(
      controller: controller,
      keyboardType: type,
      decoration: inputDecoration(title, icon, hint: hint),
    ),
  );
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;

  final pages = <Widget>[
    const HomePage(),
    const WalletPage(),
    const ProfilePage(),
    const RulesPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final items = <NavigationDestination>[
      const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'خانه'),
      const NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: Icon(Icons.account_balance_wallet),
          label: 'کیف پول'),
      const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'پروفایل'),
      const NavigationDestination(
          icon: Icon(Icons.gavel_outlined),
          selectedIcon: Icon(Icons.gavel),
          label: 'قوانین'),
    ];

    if (AppUser.isAdmin) {
      items.add(const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          label: 'مدیریت'));
    }

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          ...pages,
          if (AppUser.isAdmin) const AdminPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: items,
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('زرین کلیک',
                    style: TextStyle(
                        color: navy,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ),
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NotificationsPage()),
                ),
                icon: const Icon(Icons.notifications_none,
                    color: navy, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [navy, Color(0xFF304B70)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('طرح‌های ویژه',
                    style: TextStyle(color: gold, fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                  'با انتخاب طرح مناسب، امکانات بیشتری دریافت کنید.',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () => message(
                      context, 'بخش خرید طرح در حال آماده‌سازی است'),
                  child: const Text('مشاهده طرح‌ها'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text('تبلیغات بنری',
              style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy)),
          const SizedBox(height: 12),
          const AdPlaceholder(
            icon: Icons.image,
            title: 'تبلیغات کاربران',
            subtitle: 'تبلیغات بنری را مشاهده کنید و پاداش بگیرید.',
          ),
          const SizedBox(height: 24),
          const Text('تبلیغات ویدئویی',
              style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy)),
          const SizedBox(height: 12),
          const AdPlaceholder(
            icon: Icons.play_circle_outline,
            title: 'تبلیغات ادیوری',
            subtitle: 'تماشای ویدئوهای تبلیغاتی',
          ),
        ],
      ),
    );
  }
}

class AdPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const AdPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFFFF2D5),
            child: Icon(icon, color: navy),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 5),
                Text(subtitle,
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
    );
  }
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('کیف پول',
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: navy)),
          const SizedBox(height: 20),
          const WalletCard(
            title: 'کیف درآمد',
            amount: '۰ تومان',
            description: 'موجودی قابل برداشت',
            icon: Icons.trending_up,
          ),
          const SizedBox(height: 15),
          const WalletCard(
            title: 'کیف خرید',
            amount: '۰ تومان',
            description: 'موجودی قابل استفاده برای خرید',
            icon: Icons.shopping_bag_outlined,
          ),
          const SizedBox(height: 20),
          actionTile(context, 'افزایش موجودی کیف خرید',
              Icons.add_card, const DepositPage()),
          actionTile(context, 'درخواست برداشت',
              Icons.payments_outlined, const WithdrawPage()),
          actionTile(context, 'تاریخچه تراکنش‌ها',
              Icons.history, const TransactionsPage()),
        ],
      ),
    );
  }
}

class WalletCard extends StatelessWidget {
  final String title;
  final String amount;
  final String description;
  final IconData icon;

  const WalletCard({
    super.key,
    required this.title,
    required this.amount,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: gold, size: 35),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                Text(amount,
                    style: const TextStyle(
                        color: gold,
                        fontSize: 23,
                        fontWeight: FontWeight.bold)),
                Text(description,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget actionTile(BuildContext context, String title, IconData icon,
    Widget page) {
  return Card(
    color: Colors.white,
    child: ListTile(
      leading: Icon(icon, color: navy),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => page)),
    ),
  );
}

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final amount = TextEditingController();
  final tracking = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'افزایش موجودی',
      children: [
        const InfoBox(
          text: 'شماره کارت و نام صاحب کارت مدیر در این قسمت نمایش داده می‌شود.',
        ),
        field(amount, 'مبلغ واریز به تومان', Icons.money),
        field(tracking, 'کد رهگیری پرداخت', Icons.receipt_long),
        ElevatedButton(
          onPressed: () {
            if (amount.text.isEmpty || tracking.text.isEmpty) {
              message(context, 'اطلاعات را کامل کنید');
              return;
            }
            message(context, 'درخواست آماده ثبت در سرور است');
          },
          child: const Text('ثبت درخواست واریز'),
        ),
      ],
    );
  }
}

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final amount = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'درخواست برداشت',
      children: [
        const InfoBox(
          text: 'مبلغ برداشت به شماره کارت ثبت‌شده در پروفایل ارسال خواهد شد.',
        ),
        field(amount, 'مبلغ برداشت به تومان', Icons.money),
        ElevatedButton(
          onPressed: () {
            if (amount.text.isEmpty) {
              message(context, 'مبلغ را وارد کنید');
              return;
            }
            message(context, 'درخواست آماده ثبت در سرور است');
          },
          child: const Text('ثبت درخواست برداشت'),
        ),
      ],
    );
  }
}

class FormPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const FormPage({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: children
            .map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: e,
                ))
            .toList(),
      ),
    );
  }
}

class InfoBox extends StatelessWidget {
  final String text;

  const InfoBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2D5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text),
    );
  }
}

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FormPage(
      title: 'تاریخچه تراکنش‌ها',
      children: [
        InfoBox(text: 'هنوز تراکنشی ثبت نشده است.'),
      ],
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final card = TextEditingController(text: AppUser.cardNumber);
  final owner = TextEditingController(text: AppUser.cardOwner);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('پروفایل',
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: navy)),
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 40,
            backgroundColor: navy,
            child: Icon(Icons.person, color: gold, size: 45),
          ),
          const SizedBox(height: 20),
          profileInfo('نام', AppUser.firstName),
          profileInfo('نام خانوادگی', AppUser.lastName),
          profileInfo('ایمیل', AppUser.email),
          profileInfo('شماره تلفن', AppUser.phone),
          profileInfo('تاریخ تولد', AppUser.birthday),
          const SizedBox(height: 20),
          const Text('اطلاعات کارت بانکی',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          field(card, 'شماره کارت', Icons.credit_card,
              type: TextInputType.number),
          field(owner, 'نام صاحب کارت', Icons.person),
          ElevatedButton(
            onPressed: () {
              AppUser.cardNumber = card.text;
              AppUser.cardOwner = owner.text;
              message(context, 'اطلاعات کارت در این نسخه محلی ذخیره شد');
            },
            child: const Text('ذخیره اطلاعات کارت'),
          ),
          const SizedBox(height: 15),
          actionTile(context, 'تغییر رمز عبور',
              Icons.lock_reset, const ChangePasswordPage()),
          actionTile(context, 'ارتباط با پشتیبانی',
              Icons.support_agent, const TicketsPage()),
        ],
      ),
    );
  }
}

Widget profileInfo(String title, String value) {
  return Card(
    color: Colors.white,
    child: ListTile(
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(value.isEmpty ? 'ثبت نشده' : value),
    ),
  );
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final oldPass = TextEditingController();
  final newPass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'تغییر رمز عبور',
      children: [
        field(oldPass, 'رمز عبور فعلی', Icons.lock),
        field(newPass, 'رمز عبور جدید', Icons.lock_reset),
        ElevatedButton(
          onPressed: () {
            if (oldPass.text != AppUser.password ||
                newPass.text.length < 6) {
              message(context, 'رمز فعلی یا رمز جدید معتبر نیست');
              return;
            }
            AppUser.password = newPass.text;
            message(context, 'رمز در این نسخه محلی تغییر کرد');
          },
          child: const Text('تغییر رمز'),
        ),
      ],
    );
  }
}

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  final subject = TextEditingController();
  final body = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'پشتیبانی و تیکت',
      children: [
        field(subject, 'موضوع تیکت', Icons.subject),
        TextField(
          controller: body,
          maxLines: 5,
          decoration: inputDecoration('متن پیام', Icons.message),
        ),
        ElevatedButton(
          onPressed: () {
            if (subject.text.isEmpty || body.text.isEmpty) {
              message(context, 'موضوع و متن پیام را وارد کنید');
              return;
            }
            message(context, 'تیکت آماده ثبت در سرور است');
          },
          child: const Text('ارسال تیکت'),
        ),
      ],
    );
  }
}

class RulesPage extends StatelessWidget {
  const RulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Center(
        child: Text('قوانین و مقررات',
            style: TextStyle(
                fontSize: 24,
                color: navy,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FormPage(
      title: 'اعلان‌ها',
      children: [
        InfoBox(text: 'در حال حاضر اعلان جدیدی وجود ندارد.'),
      ],
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = [
      ['ثبت تبلیغ', Icons.add_box_outlined],
      ['مدیریت واریزها', Icons.account_balance],
      ['مدیریت برداشت‌ها', Icons.payments],
      ['تیکت‌ها', Icons.support_agent],
      ['کاربران', Icons.people],
      ['تبلیغات', Icons.campaign],
      ['ارسال اعلان', Icons.notifications_active],
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('پنل مدیریت',
              style: TextStyle(
                  fontSize: 25,
                  color: navy,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          for (final section in sections)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(section[1] as IconData, color: navy),
                title: Text(section[0] as String),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminSectionPage(
                        title: section[0] as String),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AdminSectionPage extends StatelessWidget {
  final String title;

  const AdminSectionPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: title,
      children: [
        InfoBox(text: 'بخش $title برای اتصال به سرور آماده شده است.'),
      ],
    );
  }
}
