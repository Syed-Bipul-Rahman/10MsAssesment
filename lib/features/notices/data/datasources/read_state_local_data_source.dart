import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which notices were read on this device, so the read state
/// survives an app restart even though the mock server forgets it.
class ReadStateLocalDataSource {
  const ReadStateLocalDataSource(this._prefs);

  static const _key = 'notices.read_ids';

  final SharedPreferences _prefs;

  Set<String> readIds() => (_prefs.getStringList(_key) ?? const []).toSet();

  Future<void> addReadIds(Iterable<String> ids) async {
    final merged = {...readIds(), ...ids}.toList()..sort();
    await _prefs.setStringList(_key, merged);
  }
}
