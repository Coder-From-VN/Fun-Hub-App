import 'package:flutter/material.dart';

import '../models/module_entry.dart';
import 'subscriptions_screen.dart';

/// Launcher grid for installed FunHub modules. Tapping a tile pushes that
/// module's own screen — modules stay self-contained, this list is the
/// only thing that needs to change to add a new one.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  static final _modules = [
    ModuleEntry(
      name: 'Countdown',
      icon: Icons.hourglass_bottom,
      builder: (context) => const SubscriptionsScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_modules.isEmpty) {
      return const Center(child: Text('No modules installed yet.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: _modules.length,
      itemBuilder: (context, index) {
        final module = _modules[index];
        return _ModuleTile(
          module: module,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: module.builder,
              settings: RouteSettings(name: module.name),
            ),
          ),
        );
      },
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.module, required this.onTap});

  final ModuleEntry module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(radius: 28, child: Icon(module.icon)),
          const SizedBox(height: 8),
          Text(module.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
