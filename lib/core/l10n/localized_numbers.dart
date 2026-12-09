import 'package:intl/intl.dart';

/// Formats whole numbers in the script of [languageCode], so Bangla users
/// see ৩ instead of 3.
String formatCount(int value, String languageCode) =>
    NumberFormat.decimalPattern(languageCode).format(value);
