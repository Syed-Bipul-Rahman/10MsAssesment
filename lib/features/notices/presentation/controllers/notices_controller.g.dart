// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice feed and every change to read state.
///
/// Read changes are optimistic: the UI updates first, the save runs after,
/// and only the notices this call changed are rolled back if it fails.
/// Methods return `false` on failure so the screen can offer Retry. They
/// never throw, so no raw error reaches the UI.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice feed and every change to read state.
///
/// Read changes are optimistic: the UI updates first, the save runs after,
/// and only the notices this call changed are rolled back if it fails.
/// Methods return `false` on failure so the screen can offer Retry. They
/// never throw, so no raw error reaches the UI.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticeFeed> {
  /// Owns the notice feed and every change to read state.
  ///
  /// Read changes are optimistic: the UI updates first, the save runs after,
  /// and only the notices this call changed are rolled back if it fails.
  /// Methods return `false` on failure so the screen can offer Retry. They
  /// never throw, so no raw error reaches the UI.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'854352c5119d087e2ce86d36b9140009120678f7';

/// Owns the notice feed and every change to read state.
///
/// Read changes are optimistic: the UI updates first, the save runs after,
/// and only the notices this call changed are rolled back if it fails.
/// Methods return `false` on failure so the screen can offer Retry. They
/// never throw, so no raw error reaches the UI.

abstract class _$NoticesController extends $AsyncNotifier<NoticeFeed> {
  FutureOr<NoticeFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeFeed>, NoticeFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeFeed>, NoticeFeed>,
              AsyncValue<NoticeFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
