import 'package:freezed_annotation/freezed_annotation.dart';

import 'localized_text.dart';
import 'notice_category.dart';

part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional link shown as an attachment chip.
    String? attachmentUrl,
  }) = _Notice;
}
