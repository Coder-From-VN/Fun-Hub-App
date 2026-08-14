import 'package:flutter/material.dart';

/// Exists with the correct shape for later wiring, not reachable from the
/// default route yet since Home isn't gated behind auth.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: wire real auth flow — hook this form up to AuthService.login and
    // navigate to Home via go_router on success.
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Password'), obscureText: true),
          ],
        ),
      ),
    );
  }
}
