import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/localized_numbers.dart';
import '../../domain/entities/notice_category.dart';

extension NoticeCategoryLabels on NoticeCategory {
  String label(BuildContext context) => switch (this) {
    NoticeCategory.exams => context.tr(LocaleKeys.category_exams),
    NoticeCategory.classes => context.tr(LocaleKeys.category_classes),
    NoticeCategory.general => context.tr(LocaleKeys.category_general),
  };

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };
}

/// "Just now", "45 min ago", "2 h ago", "Yesterday", "Mon", then "30 Nov".
///
/// Measured against [now], which is the server time of the feed.
String relativeTimeLabel(
  BuildContext context,
  DateTime publishedAt,
  DateTime now,
) {
  final lang = context.locale.languageCode;
  final published = publishedAt.toLocal();
  final current = now.toLocal();
  final age = current.difference(published);

  if (age.inMinutes < 1) return context.tr(LocaleKeys.time_just_now);
  if (age.inHours < 1) {
    return context.plural(
      LocaleKeys.time_minutes_ago,
      age.inMinutes,
      args: [formatCount(age.inMinutes, lang)],
    );
  }

  final today = DateUtils.dateOnly(current);
  final days = today.difference(DateUtils.dateOnly(published)).inDays;

  if (days == 0) {
    return context.plural(
      LocaleKeys.time_hours_ago,
      age.inHours,
      args: [formatCount(age.inHours, lang)],
    );
  }
  if (days == 1) return context.tr(LocaleKeys.time_yesterday);
  if (days < 7) {
    return _weekdayFormats
        .putIfAbsent(lang, () => DateFormat.E(lang))
        .format(published);
  }
  return _dayMonthFormats
      .putIfAbsent(lang, () => DateFormat.MMMd(lang))
      .format(published);
}

final _weekdayFormats = <String, DateFormat>{};
final _dayMonthFormats = <String, DateFormat>{};
