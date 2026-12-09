import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A fake notice server that plugs into Dio as its HTTP adapter.
///
/// The app talks to it with real Dio requests, so the remote data source,
/// error mapping and JSON parsing are the same code that would talk to a
/// real backend. Only this class would be removed.
///
/// | Call                          | Answer                          |
/// |-------------------------------|---------------------------------|
/// | GET  /notices                 | `{ server_time, notices }`      |
/// | GET  /notices?filter=unread   | same shape, unread only         |
/// | POST /notices/{id}/read       | `{ id, is_read: true }`         |
/// | POST /notices/read-all        | `{ updated: <count> }`          |
///
/// Read flags live in memory here, so after a successful save the next GET
/// returns the new state. (The client also persists them; see
/// `ReadStateLocalDataSource`.)
class MockNoticeApiAdapter implements HttpClientAdapter {
  MockNoticeApiAdapter({
    required this.loadSeed,
    required this.isOnline,
    required this.takeLoadFailure,
    required this.takeSaveFailure,
    required this.serveEmpty,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 600),
  });

  /// Reads the seed JSON (the bundled `assets/mock/notices.json`).
  final Future<String> Function() loadSeed;

  /// Whether the device has a network. When it has none the adapter fails
  /// like a real request would, so "turn off the internet" shows the error
  /// state even though no real server is involved.
  final Future<bool> Function() isOnline;

  /// Debug switches. Each returns true once when armed.
  final bool Function() takeLoadFailure;
  final bool Function() takeSaveFailure;
  final bool Function() serveEmpty;

  /// The brief asks for a 5 second answer on loads so the skeleton is
  /// clearly visible. Saves are faster so the optimistic UI is the star.
  final Duration loadDelay;
  final Duration saveDelay;

  static final _markOnePath = RegExp(r'^/notices/([^/]+)/read$');

  Map<String, dynamic>? _seed;
  final Map<String, bool> _readFlags = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!await isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No network connection',
      );
    }

    final path = options.uri.path;
    final isLoad = options.method == 'GET';
    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);

    if (isLoad ? takeLoadFailure() : takeSaveFailure()) {
      return _json({'message': 'Simulated server error'}, 500);
    }

    await _ensureSeeded();

    if (isLoad && path == '/notices') {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(_listResponse(unreadOnly: unreadOnly), 200);
    }

    if (options.method == 'POST' && path == '/notices/read-all') {
      final changed = _readFlags.entries.where((e) => !e.value).length;
      _readFlags.updateAll((_, _) => true);
      return _json({'updated': changed}, 200);
    }

    final markOne = _markOnePath.firstMatch(path);
    if (options.method == 'POST' && markOne != null) {
      final id = markOne.group(1)!;
      if (!_readFlags.containsKey(id)) {
        return _json({'message': 'Notice not found'}, 404);
      }
      _readFlags[id] = true;
      return _json({'id': id, 'is_read': true}, 200);
    }

    return _json({'message': 'Not found'}, 404);
  }

  Map<String, dynamic> _listResponse({required bool unreadOnly}) {
    final seedNotices = (_seed!['notices'] as List)
        .cast<Map<String, dynamic>>();

    final notices = <Map<String, dynamic>>[
      // To see the empty state by hand, comment out the next line
      // (or use the "Serve an empty list" debug switch).
      if (!serveEmpty()) ...seedNotices,
    ];

    return {
      'server_time': _seed!['server_time'],
      'notices': [
        for (final notice in notices)
          if (!unreadOnly || _readFlags[notice['id']] == false)
            {...notice, 'is_read': _readFlags[notice['id']]},
      ],
    };
  }

  Future<void> _ensureSeeded() async {
    if (_seed != null) return;
    _seed = jsonDecode(await loadSeed()) as Map<String, dynamic>;
    for (final notice in (_seed!['notices'] as List)) {
      final map = notice as Map<String, dynamic>;
      _readFlags[map['id'] as String] = map['is_read'] as bool;
    }
  }

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
