/// The kinds of notice the school sends.
enum NoticeCategory {
  exams,
  classes,
  general;

  /// Maps an API value to a category. Unknown values fall back to [general]
  /// so a new server-side category never breaks the list.
  static NoticeCategory fromKey(String key) =>
      NoticeCategory.values.asNameMap()[key] ?? NoticeCategory.general;
}
