import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'mock_failure_switch.freezed.dart';
part 'mock_failure_switch.g.dart';

/// The switches the mock API checks before it answers.
///
/// The brief asks for no random errors. Instead, a developer arms a failure
/// on purpose and it fires exactly once. That makes the error state and the
/// rollback easy to show and to repeat.
@freezed
abstract class MockFailureState with _$MockFailureState {
  const factory MockFailureState({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool serveEmpty,
  }) = _MockFailureState;
}

@Riverpod(keepAlive: true)
class MockFailureSwitch extends _$MockFailureSwitch {
  @override
  MockFailureState build() => const MockFailureState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setServeEmpty(bool value) => state = state.copyWith(serveEmpty: value);

  /// Returns true once if a load failure is armed, then disarms it.
  bool consumeLoadFailure() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true once if a save failure is armed, then disarms it.
  bool consumeSaveFailure() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
