import 'package:dio/dio.dart';

import '../models/notice_dto.dart';

/// Thin HTTP layer: builds requests and parses JSON. No business rules.
class NoticeRemoteDataSource {
  const NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markAsRead(String id) =>
      _dio.post<Map<String, dynamic>>('/notices/$id/read');

  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data!['updated'] as int;
  }
}
