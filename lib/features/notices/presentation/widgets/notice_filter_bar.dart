import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/localized_numbers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/notice_view_state.dart';

class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedNoticeFilterProvider);
    final unread = ref.watch(unreadCountProvider);
    final spacing = context.spacing;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.xs,
        spacing.lg,
        spacing.sm,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final filter in NoticeFilter.values)
              ChoiceChip(
                label: filter == NoticeFilter.unread
                    ? _UnreadLabel(count: unread, selected: selected == filter)
                    : Text(_label(context, filter)),
                selected: selected == filter,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => ref
                    .read(selectedNoticeFilterProvider.notifier)
                    .select(filter),
              ),
          ],
        ),
      ),
    );
  }

  static String _label(BuildContext context, NoticeFilter filter) =>
      switch (filter) {
        NoticeFilter.all => context.tr(LocaleKeys.filters_all),
        NoticeFilter.unread => context.tr(LocaleKeys.filters_unread),
        NoticeFilter.exams => context.tr(LocaleKeys.filters_exams),
        NoticeFilter.classes => context.tr(LocaleKeys.filters_classes),
        NoticeFilter.general => context.tr(LocaleKeys.filters_general),
      };
}

/// "Unread" plus a count badge that updates the moment a notice is opened.
class _UnreadLabel extends StatelessWidget {
  const _UnreadLabel({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final lang = context.locale.languageCode;

    return Semantics(
      label: context.plural(
        LocaleKeys.notices_unread_count,
        count,
        args: [formatCount(count, lang)],
      ),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.tr(LocaleKeys.filters_unread)),
          if (count > 0) ...[
            SizedBox(width: spacing.xs + spacing.xxs),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Container(
                key: ValueKey(count),
                constraints: const BoxConstraints(minWidth: 20),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.xs + spacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.onPrimary : scheme.primary,
                  borderRadius: BorderRadius.circular(spacing.radiusPill),
                ),
                child: Text(
                  formatCount(count, lang),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.primary : scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
