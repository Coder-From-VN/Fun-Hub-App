import 'package:flutter/widgets.dart';

/// One installable "app" shown as a tile in the Modules launcher.
/// New modules are added here — this list is the only place a new
/// module needs to be registered; the module's own screen stays isolated.
class ModuleEntry {
  const ModuleEntry({required this.name, required this.icon, required this.builder});

  final String name;
  final IconData icon;
  final WidgetBuilder builder;
}
