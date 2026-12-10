import 'package:flutter/material.dart';

/// Spacing and radius tokens, read from the theme so widgets never use
/// magic numbers: `context.spacing.md`.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.radiusPill = 999,
    this.contentMaxWidth = 720,
    this.messageMaxWidth = 420,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radiusSm;
  final double radiusMd;
  final double radiusPill;

  /// Widest the notice column grows on tablets and desktops.
  final double contentMaxWidth;

  /// Widest a centred empty or error message grows.
  final double messageMaxWidth;

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Extra colours the Material [ColorScheme] has no slot for.
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadBorder,
    required this.iconTile,
    required this.skeleton,
    required this.errorTile,
    required this.snackAction,
  });

  /// Outline of an unread card.
  final Color unreadBorder;

  /// Background of the category icon tile.
  final Color iconTile;

  /// Fill of skeleton placeholders.
  final Color skeleton;

  /// Soft background behind the error icon.
  final Color errorTile;

  /// Action label on the dark snackbar ("RETRY").
  final Color snackAction;

  @override
  NoticeColors copyWith({
    Color? unreadBorder,
    Color? iconTile,
    Color? skeleton,
    Color? errorTile,
    Color? snackAction,
  }) => NoticeColors(
    unreadBorder: unreadBorder ?? this.unreadBorder,
    iconTile: iconTile ?? this.iconTile,
    skeleton: skeleton ?? this.skeleton,
    errorTile: errorTile ?? this.errorTile,
    snackAction: snackAction ?? this.snackAction,
  );

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    return NoticeColors(
      unreadBorder: Color.lerp(unreadBorder, other.unreadBorder, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTile: Color.lerp(errorTile, other.errorTile, t)!,
      snackAction: Color.lerp(snackAction, other.snackAction, t)!,
    );
  }
}

extension ThemeTokens on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
