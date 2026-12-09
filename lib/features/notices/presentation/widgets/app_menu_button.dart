import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import 'debug_tools_sheet.dart';

enum _MenuAction { english, bangla, system, light, dark, debug }

/// Language, theme and (debug builds only) the mock API switches.
class AppMenuButton extends ConsumerWidget {
  const AppMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final lang = context.locale.languageCode;

    PopupMenuItem<_MenuAction> item(
      _MenuAction value,
      String label, {
      required bool checked,
    }) => CheckedPopupMenuItem(
      value: value,
      checked: checked,
      child: Text(label),
    );

    return PopupMenuButton<_MenuAction>(
      tooltip: context.tr(LocaleKeys.menu_more),
      icon: const Icon(Icons.more_vert),
      onSelected: (action) {
        final theme = ref.read(themeModeControllerProvider.notifier);
        switch (action) {
          case _MenuAction.english:
            context.setLocale(const Locale('en'));
          case _MenuAction.bangla:
            context.setLocale(const Locale('bn'));
          case _MenuAction.system:
            theme.set(ThemeMode.system);
          case _MenuAction.light:
            theme.set(ThemeMode.light);
          case _MenuAction.dark:
            theme.set(ThemeMode.dark);
          case _MenuAction.debug:
            showDebugToolsSheet(context);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          height: 32,
          child: Text(context.tr(LocaleKeys.menu_language)),
        ),
        item(
          _MenuAction.english,
          context.tr(LocaleKeys.language_en),
          checked: lang == 'en',
        ),
        item(
          _MenuAction.bangla,
          context.tr(LocaleKeys.language_bn),
          checked: lang == 'bn',
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          enabled: false,
          height: 32,
          child: Text(context.tr(LocaleKeys.menu_theme)),
        ),
        item(
          _MenuAction.system,
          context.tr(LocaleKeys.menu_theme_system),
          checked: themeMode == ThemeMode.system,
        ),
        item(
          _MenuAction.light,
          context.tr(LocaleKeys.menu_theme_light),
          checked: themeMode == ThemeMode.light,
        ),
        item(
          _MenuAction.dark,
          context.tr(LocaleKeys.menu_theme_dark),
          checked: themeMode == ThemeMode.dark,
        ),
        if (kDebugMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _MenuAction.debug,
            child: Row(
              children: [
                const Icon(Icons.bug_report_outlined, size: 20),
                const SizedBox(width: 12),
                Text(context.tr(LocaleKeys.menu_debug_tools)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
