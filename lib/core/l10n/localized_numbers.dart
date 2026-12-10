import 'package:intl/intl.dart';

final _formats = <String, NumberFormat>{};

/// Formats whole numbers in the script of [languageCode], so Bangla users
/// see ৩ instead of 3.
String formatCount(int value, String languageCode) => _formats
    .putIfAbsent(languageCode, () => NumberFormat.decimalPattern(languageCode))
    .format(value);
