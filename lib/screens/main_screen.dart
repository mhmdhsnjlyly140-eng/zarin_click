
import 'package:flutter/material.dart';
import 'home_tab.dart';
import 'wallet_tab.dart';
import 'advertise_tab.dart';
import 'profile_tab.dart';
import 'admin_screen.dart';

class MainScreen extends StatefulWidget {
  final String token;
  final bool isAdmin;

  const MainScreen({
    super.key,
    required this.token,
    required this.isAdmin,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(token: widget.token),
      WalletTab(token: widget.token),
      AdvertiseTab(token: widget.token),
      ProfileTab(token: widget.token),
      if (widget.isAdmin) AdminScreen(token: widget.token),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'خانه',
      ),
      const NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'کیف پول',
      ),
      const NavigationDestination(
        icon: Icon(Icons.campaign_outlined),
        selectedIcon: Icon(Icons.campaign),
        label: 'تبلیغات',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'پروفایل',
      ),
      if (widget.isAdmin)
        const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings),
          label: 'مدیریت',
        ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) {
            setState(() => index = value);
          },
          destinations: destinations,
        ),
      ),
    );
  }
}
