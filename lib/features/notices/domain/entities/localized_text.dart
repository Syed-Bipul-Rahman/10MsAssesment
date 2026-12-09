import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';

/// Text the server sends in both supported languages.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  /// Picks the text for [languageCode], falling back to English when the
  /// Bangla copy is missing.
  String resolve(String languageCode) =>
      languageCode == 'bn' && bn.trim().isNotEmpty ? bn : en;
}
