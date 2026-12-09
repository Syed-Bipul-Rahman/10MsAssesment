import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Light and dark themes built from the brief's palette:
/// cyan #0891B2, mist #E6F6FA, ink #0F2530 and red #E5484D.
abstract final class AppTheme {
  static const _cyan = Color(0xFF0891B2);
  static const _mist = Color(0xFFE6F6FA);
  static const _ink = Color(0xFF0F2530);
  static const _red = Color(0xFFE5484D);

  static const _spacing = AppSpacing();

  static ThemeData get light => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: _cyan,
      onPrimary: Colors.white,
      primaryContainer: _mist,
      onPrimaryContainer: Color(0xFF0B4F61),
      secondary: Color(0xFF4F6B76),
      onSecondary: Colors.white,
      error: _red,
      onError: Colors.white,
      errorContainer: Color(0xFFFDECEC),
      onErrorContainer: Color(0xFF8A1C20),
      surface: Colors.white,
      onSurface: _ink,
      onSurfaceVariant: Color(0xFF5B6E77),
      surfaceContainerLow: Color(0xFFF7FAFB),
      outline: Color(0xFF9AAAB2),
      outlineVariant: Color(0xFFE1E8EB),
      inverseSurface: _ink,
      onInverseSurface: Colors.white,
      inversePrimary: Color(0xFF67D3EC),
    ),
    const NoticeColors(
      unreadBorder: Color(0xFF9BD8E8),
      iconTile: _mist,
      skeleton: Color(0xFFDDE3EC),
      errorTile: Color(0xFFFBE5E1),
      snackAction: Color(0xFFF5A524),
    ),
  );

  static ThemeData get dark => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF38BCD9),
      onPrimary: _ink,
      primaryContainer: Color(0xFF0E3A47),
      onPrimaryContainer: _mist,
      secondary: Color(0xFF9FB6BF),
      onSecondary: _ink,
      error: Color(0xFFFF6B6F),
      onError: _ink,
      errorContainer: Color(0xFF4A1C1E),
      onErrorContainer: Color(0xFFFFDADA),
      surface: Color(0xFF0B1A21),
      onSurface: Color(0xFFE6F1F4),
      onSurfaceVariant: Color(0xFF9DB0B8),
      surfaceContainerLow: Color(0xFF11242C),
      outline: Color(0xFF5B707A),
      outlineVariant: Color(0xFF1F3640),
      inverseSurface: Color(0xFFE6F1F4),
      onInverseSurface: _ink,
      inversePrimary: _cyan,
    ),
    const NoticeColors(
      unreadBorder: Color(0xFF1E6A7E),
      iconTile: Color(0xFF123843),
      skeleton: Color(0xFF1C2F38),
      errorTile: Color(0xFF3A2124),
      snackAction: Color(0xFFB86E00),
    ),
  );

  static ThemeData _build(ColorScheme scheme, NoticeColors noticeColors) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
    final text = base.textTheme;

    return base.copyWith(
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusMd),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        side: BorderSide(color: scheme.outline),
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: noticeColors.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusSm),
        ),
      ),
    );
  }
}
