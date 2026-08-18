// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'module_backgrounds_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Maps a module's [ModuleEntry.name] to a local file path picked by the
/// user as that module's tile background. Purely cosmetic — unrelated to
/// module data/behavior — so it's kept as its own small provider rather
/// than folded into any one module's state.

@ProviderFor(ModuleBackgrounds)
final moduleBackgroundsProvider = ModuleBackgroundsProvider._();

/// Maps a module's [ModuleEntry.name] to a local file path picked by the
/// user as that module's tile background. Purely cosmetic — unrelated to
/// module data/behavior — so it's kept as its own small provider rather
/// than folded into any one module's state.
final class ModuleBackgroundsProvider
    extends $AsyncNotifierProvider<ModuleBackgrounds, Map<String, String>> {
  /// Maps a module's [ModuleEntry.name] to a local file path picked by the
  /// user as that module's tile background. Purely cosmetic — unrelated to
  /// module data/behavior — so it's kept as its own small provider rather
  /// than folded into any one module's state.
  ModuleBackgroundsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moduleBackgroundsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moduleBackgroundsHash();

  @$internal
  @override
  ModuleBackgrounds create() => ModuleBackgrounds();
}

String _$moduleBackgroundsHash() => r'71f597c2e53e6b54bedc3350f23c655360ccca10';

/// Maps a module's [ModuleEntry.name] to a local file path picked by the
/// user as that module's tile background. Purely cosmetic — unrelated to
/// module data/behavior — so it's kept as its own small provider rather
/// than folded into any one module's state.

abstract class _$ModuleBackgrounds extends $AsyncNotifier<Map<String, String>> {
  FutureOr<Map<String, String>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<Map<String, String>>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Map<String, String>>, Map<String, String>>,
              AsyncValue<Map<String, String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
