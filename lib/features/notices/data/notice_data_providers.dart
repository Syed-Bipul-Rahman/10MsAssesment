import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/mock_failure_switch.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/repositories/notice_repository.dart';
import 'datasources/notice_remote_data_source.dart';
import 'datasources/read_state_local_data_source.dart';
import 'mock/mock_notice_api_adapter.dart';
import 'repositories/notice_repository_impl.dart';

part 'notice_data_providers.g.dart';

/// Fictional host. Every request is answered by [MockNoticeApiAdapter].
const _mockBaseUrl = 'https://mock-api.notice101.local';

@Riverpod(keepAlive: true)
MockNoticeApiAdapter mockNoticeApiAdapter(Ref ref) {
  MockFailureSwitch switches() => ref.read(mockFailureSwitchProvider.notifier);

  return MockNoticeApiAdapter(
    loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
    isOnline: () async {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    },
    takeLoadFailure: () => switches().consumeLoadFailure(),
    takeSaveFailure: () => switches().consumeSaveFailure(),
    serveEmpty: () => ref.read(mockFailureSwitchProvider).serveEmpty,
  );
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _mockBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.httpClientAdapter = ref.watch(mockNoticeApiAdapterProvider);
  ref.onDispose(dio.close);
  return dio;
}

/// The data-layer implementation of [NoticeRepository]. `main.dart` plugs
/// it into `noticeRepositoryProvider`.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  remote: NoticeRemoteDataSource(ref.watch(dioProvider)),
  local: ReadStateLocalDataSource(ref.watch(sharedPreferencesProvider)),
);
