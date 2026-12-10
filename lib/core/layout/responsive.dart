import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';

extension ResponsiveLayout on BuildContext {
  /// Side padding that centres content at [AppSpacing.contentMaxWidth]
  /// while keeping scrolling and pull to refresh full width.
  double contentGutter(double availableWidth) => math.max(
    spacing.lg,
    (availableWidth - spacing.contentMaxWidth) / 2 + spacing.lg,
  );

  /// Matches floating snackbars to the content column on wide screens.
  double? get snackBarWidth {
    final screenWidth = MediaQuery.sizeOf(this).width;
    return screenWidth > spacing.contentMaxWidth
        ? spacing.contentMaxWidth - spacing.lg * 2
        : null;
  }

  /// True when the screen is too narrow, for the current text size, to fit
  /// text actions in the app bar.
  bool get prefersCompactActions =>
      MediaQuery.sizeOf(this).width <
      360 * MediaQuery.textScalerOf(this).scale(1);
}
