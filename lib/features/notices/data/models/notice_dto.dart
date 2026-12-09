import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/localized_text.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_feed.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Wire format of one notice, exactly as the API sends it (snake_case).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toEntity() => Notice(
    id: id,
    category: NoticeCategory.fromKey(category),
    title: LocalizedText(en: titleEn, bn: titleBn),
    body: LocalizedText(en: bodyEn, bn: bodyBn),
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: link,
  );
}

/// Response of `GET /notices`: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const NoticesResponseDto._();

  const factory NoticesResponseDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);

  NoticeFeed toEntity() => NoticeFeed(
    serverTime: serverTime,
    notices: [for (final dto in notices) dto.toEntity()]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
  );
}
