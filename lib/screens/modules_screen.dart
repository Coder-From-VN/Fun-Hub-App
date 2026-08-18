import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/module_entry.dart';
import '../presentation/screens/radar_screen.dart';
import '../state/module_backgrounds_provider.dart';
import 'subscriptions_screen.dart';

/// Launcher grid for installed FunHub modules. Tapping a tile pushes that
/// module's own screen — modules stay self-contained, this list is the
/// only thing that needs to change to add a new one.
class ModulesScreen extends ConsumerWidget {
  const ModulesScreen({super.key});

  static final _modules = [
    ModuleEntry(
      name: 'Countdown',
      icon: Icons.hourglass_bottom,
      builder: (context) => const SubscriptionsScreen(),
    ),
    ModuleEntry(
      name: 'Motion Radar',
      icon: Icons.radar,
      builder: (context) => const RadarScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_modules.isEmpty) {
      return const Center(child: Text('No modules installed yet.'));
    }

    final backgroundsAsync = ref.watch(moduleBackgroundsProvider);
    final backgrounds = backgroundsAsync.value ?? {};

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _modules.length,
      itemBuilder: (context, index) {
        final module = _modules[index];
        return _ModuleTile(
          module: module,
          backgroundPath: backgrounds[module.name],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: module.builder,
              settings: RouteSettings(name: module.name),
            ),
          ),
          onPickBackground: () async {
            final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
            if (picked != null) {
              await ref.read(moduleBackgroundsProvider.notifier).setBackground(module.name, picked.path);
            }
          },
        );
      },
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.module,
    required this.backgroundPath,
    required this.onTap,
    required this.onPickBackground,
  });

  final ModuleEntry module;
  final String? backgroundPath;
  final VoidCallback onTap;
  final VoidCallback onPickBackground;

  @override
  Widget build(BuildContext context) {
    final hasBackground = backgroundPath != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasBackground)
                Image.file(File(backgroundPath!), fit: BoxFit.cover)
              else
                Center(child: Icon(module.icon, size: 32)),
              if (hasBackground)
                Container(color: Colors.black.withValues(alpha: 0.35)),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    module.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: hasBackground ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: IconButton(
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.edit,
                    color: hasBackground ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onPressed: onPickBackground,
                  tooltip: 'Set background picture',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
