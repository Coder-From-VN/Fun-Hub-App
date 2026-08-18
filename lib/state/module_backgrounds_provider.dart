import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'module_backgrounds_provider.g.dart';

const _storageKey = 'module_background_images';

/// Maps a module's [ModuleEntry.name] to a local file path picked by the
/// user as that module's tile background. Purely cosmetic — unrelated to
/// module data/behavior — so it's kept as its own small provider rather
/// than folded into any one module's state.
@riverpod
class ModuleBackgrounds extends _$ModuleBackgrounds {
  @override
  Future<Map<String, String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as String));
  }

  Future<void> setBackground(String moduleName, String imagePath) async {
    final current = state.value ?? {};
    final updated = {...current, moduleName: imagePath};
    state = AsyncData(updated);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(updated));
  }
}
