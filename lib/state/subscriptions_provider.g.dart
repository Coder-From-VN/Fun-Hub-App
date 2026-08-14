// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscriptions_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SubscriptionTrackers)
final subscriptionTrackersProvider = SubscriptionTrackersProvider._();

final class SubscriptionTrackersProvider
    extends
        $AsyncNotifierProvider<
          SubscriptionTrackers,
          List<SubscriptionTracker>
        > {
  SubscriptionTrackersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionTrackersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionTrackersHash();

  @$internal
  @override
  SubscriptionTrackers create() => SubscriptionTrackers();
}

String _$subscriptionTrackersHash() =>
    r'3555a14ef8a42edb6937432c361a53676eeb1f8a';

abstract class _$SubscriptionTrackers
    extends $AsyncNotifier<List<SubscriptionTracker>> {
  FutureOr<List<SubscriptionTracker>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<SubscriptionTracker>>,
              List<SubscriptionTracker>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<SubscriptionTracker>>,
                List<SubscriptionTracker>
              >,
              AsyncValue<List<SubscriptionTracker>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
