import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Centered icon, title, message and optional action. Used for the empty,
/// "all caught up" and error states.
///
/// It sits in a scrollable so pull to refresh still works on an empty list.
class NoticeStateView extends StatelessWidget {
  const NoticeStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = NoticeStateTone.calm,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final NoticeStateTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = context.spacing;
    final isError = tone == NoticeStateTone.error;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.xxl,
                vertical: spacing.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: spacing.messageMaxWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isError
                            ? context.noticeColors.errorTile
                            : context.noticeColors.iconTile,
                      ),
                      child: Icon(
                        icon,
                        size: 34,
                        color: isError
                            ? scheme.onSurfaceVariant
                            : scheme.primary,
                      ),
                    ),
                    SizedBox(height: spacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      SizedBox(height: spacing.lg),
                      FilledButton(
                        onPressed: onAction,
                        child: Text(actionLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum NoticeStateTone { calm, error }
