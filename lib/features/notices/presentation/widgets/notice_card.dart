import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import '../utils/notice_labels.dart';

/// One notice. Tapping opens it in place to show the full text.
///
/// Unread is signalled three ways so it never relies on colour alone:
/// a "New" text label, a bold title and a full-strength card. Read notices
/// fade back (muted text and icon).
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<String> onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = context.spacing;
    final colors = context.noticeColors;
    final lang = context.locale.languageCode;

    final isUnread = !notice.isRead;
    final title = notice.title.resolve(lang);
    final meta =
        '${relativeTimeLabel(context, notice.publishedAt, serverTime)}'
        ' · ${notice.category.label(context)}';
    final emphasis = isUnread || expanded;
    final foreground = emphasis ? scheme.onSurface : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      expanded: expanded,
      label: [
        if (isUnread) context.tr(LocaleKeys.notices_state_unread),
        title,
        meta,
      ].join(', '),
      hint: expanded
          ? context.tr(LocaleKeys.notices_tap_to_close)
          : context.tr(LocaleKeys.notices_tap_to_open),
      excludeSemantics: !expanded,
      child: Card(
        shape: theme.cardTheme.shape is RoundedRectangleBorder
            ? (theme.cardTheme.shape! as RoundedRectangleBorder).copyWith(
                side: BorderSide(
                  color: isUnread ? colors.unreadBorder : scheme.outlineVariant,
                  width: isUnread ? 1.5 : 1,
                ),
              )
            : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _CategoryTile(notice: notice, muted: !emphasis),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: expanded ? null : 2,
                              overflow: expanded ? null : TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: foreground,
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              meta,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread) ...[
                        SizedBox(width: spacing.sm),
                        const _NewLabel(),
                      ],
                    ],
                  ),
                  if (expanded)
                    _Body(notice: notice, onAttachmentTap: onAttachmentTap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.notice, required this.muted});

  final Notice notice;
  final bool muted;

  static const _mutedAlpha = 0.55;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final tile = context.noticeColors.iconTile;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: muted ? tile.withValues(alpha: tile.a * _mutedAlpha) : tile,
        borderRadius: BorderRadius.circular(spacing.radiusSm),
      ),
      child: Icon(
        notice.category.icon,
        size: 22,
        color: muted
            ? scheme.onSurfaceVariant.withValues(alpha: _mutedAlpha)
            : scheme.primary,
      ),
    );
  }
}

/// Text badge for unread notices, readable without colour.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: spacing.xs),
        Text(
          context.tr(LocaleKeys.notices_new_badge),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.notice, required this.onAttachmentTap});

  final Notice notice;
  final ValueChanged<String> onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final url = notice.attachmentUrl;

    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          SizedBox(height: spacing.md),
          Text(
            notice.body.resolve(context.locale.languageCode),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          if (url != null) ...[
            SizedBox(height: spacing.md),
            ActionChip(
              avatar: Icon(
                Icons.attach_file,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              label: Text(context.tr(LocaleKeys.notices_attachment)),
              tooltip: url,
              onPressed: () => onAttachmentTap(url),
            ),
          ],
        ],
      ),
    );
  }
}
