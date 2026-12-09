import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/mock_failure_switch.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/notices_controller.dart';

Future<void> showDebugToolsSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  showDragHandle: true,
  builder: (_) => const _DebugToolsSheet(),
);

/// The "small debug switch" from the brief: arm a failure for the next
/// load or save, or make the API answer with an empty list.
class _DebugToolsSheet extends ConsumerWidget {
  const _DebugToolsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mockFailureSwitchProvider);
    final switches = ref.read(mockFailureSwitchProvider.notifier);
    final spacing = context.spacing;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.xl),
              child: Text(
                context.tr(LocaleKeys.debug_title),
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.xl,
                spacing.xs,
                spacing.xl,
                spacing.sm,
              ),
              child: Text(
                context.tr(LocaleKeys.debug_subtitle),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SwitchListTile(
              title: Text(context.tr(LocaleKeys.debug_fail_next_load)),
              subtitle: Text(context.tr(LocaleKeys.debug_fail_next_load_hint)),
              value: state.failNextLoad,
              onChanged: switches.setFailNextLoad,
            ),
            SwitchListTile(
              title: Text(context.tr(LocaleKeys.debug_fail_next_save)),
              subtitle: Text(context.tr(LocaleKeys.debug_fail_next_save_hint)),
              value: state.failNextSave,
              onChanged: switches.setFailNextSave,
            ),
            SwitchListTile(
              title: Text(context.tr(LocaleKeys.debug_serve_empty)),
              subtitle: Text(context.tr(LocaleKeys.debug_serve_empty_hint)),
              value: state.serveEmpty,
              onChanged: switches.setServeEmpty,
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(context.tr(LocaleKeys.debug_reload)),
              subtitle: Text(context.tr(LocaleKeys.debug_reload_hint)),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).retry();
              },
            ),
          ],
        ),
      ),
    );
  }
}
