import 'package:flutter/material.dart';

import 'modules_screen.dart';
import '../widgets/app_nav_bar.dart';

/// Default route — reachable directly, no auth check.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  static const _titles = ['Home', 'Modules', 'Profile'];

  static const _tabs = [
    Center(child: Text('No modules installed yet.')),
    ModulesScreen(),
    Center(child: Text('Profile screen placeholder.')),
  ];

  @override
  Widget build(BuildContext context) {
    // TODO: wire real auth flow — this screen is intentionally reachable
    // without a login check; add a redirect guard in app_router.dart once
    // FunHub.Api's Identity endpoints are confirmed ready.
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex])),
      body: _tabs[_currentIndex],
      bottomNavigationBar: AppNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
