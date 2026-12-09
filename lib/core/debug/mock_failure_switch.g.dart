// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_failure_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MockFailureSwitch)
final mockFailureSwitchProvider = MockFailureSwitchProvider._();

final class MockFailureSwitchProvider
    extends $NotifierProvider<MockFailureSwitch, MockFailureState> {
  MockFailureSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockFailureSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockFailureSwitchHash();

  @$internal
  @override
  MockFailureSwitch create() => MockFailureSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockFailureState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockFailureState>(value),
    );
  }
}

String _$mockFailureSwitchHash() => r'bf1c71a84e5137d30437821348d61d82ca549c4a';

abstract class _$MockFailureSwitch extends $Notifier<MockFailureState> {
  MockFailureState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MockFailureState, MockFailureState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MockFailureState, MockFailureState>,
              MockFailureState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
