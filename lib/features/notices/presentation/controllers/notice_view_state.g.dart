// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SelectedNoticeFilter)
final selectedNoticeFilterProvider = SelectedNoticeFilterProvider._();

final class SelectedNoticeFilterProvider
    extends $NotifierProvider<SelectedNoticeFilter, NoticeFilter> {
  SelectedNoticeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedNoticeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedNoticeFilterHash();

  @$internal
  @override
  SelectedNoticeFilter create() => SelectedNoticeFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$selectedNoticeFilterHash() =>
    r'7c9b5da3471aa57090562c8a9d77183a48af53d5';

abstract class _$SelectedNoticeFilter extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The one notice currently opened in place, or null.
///
/// Changing the filter closes it, so a notice kept visible under "Unread"
/// (see [visibleNotices]) does not linger after the student moves on.

@ProviderFor(ExpandedNoticeId)
final expandedNoticeIdProvider = ExpandedNoticeIdProvider._();

/// The one notice currently opened in place, or null.
///
/// Changing the filter closes it, so a notice kept visible under "Unread"
/// (see [visibleNotices]) does not linger after the student moves on.
final class ExpandedNoticeIdProvider
    extends $NotifierProvider<ExpandedNoticeId, String?> {
  /// The one notice currently opened in place, or null.
  ///
  /// Changing the filter closes it, so a notice kept visible under "Unread"
  /// (see [visibleNotices]) does not linger after the student moves on.
  ExpandedNoticeIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeIdHash();

  @$internal
  @override
  ExpandedNoticeId create() => ExpandedNoticeId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeIdHash() => r'9efe4afffdd48b76086ef238257164ba2b6531a3';

/// The one notice currently opened in place, or null.
///
/// Changing the filter closes it, so a notice kept visible under "Unread"
/// (see [visibleNotices]) does not linger after the student moves on.

abstract class _$ExpandedNoticeId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Notices shown for the selected filter.
///
/// The opened notice stays visible under "Unread" even though opening it
/// marked it read. Otherwise it would vanish while the student reads it.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// Notices shown for the selected filter.
///
/// The opened notice stays visible under "Unread" even though opening it
/// marked it read. Otherwise it would vanish while the student reads it.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// Notices shown for the selected filter.
  ///
  /// The opened notice stays visible under "Unread" even though opening it
  /// marked it read. Otherwise it would vanish while the student reads it.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'69bdef60967d455e15ede04b7488b1ef461dc82a';

/// Only rebuilds listeners when the number itself changes.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Only rebuilds listeners when the number itself changes.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Only rebuilds listeners when the number itself changes.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'88cb84da2bf2972ae7e4b65b621c492a814b9ed9';
