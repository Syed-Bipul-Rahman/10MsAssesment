import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_failure.dart';
import '../../domain/entities/notice_feed.dart';
import '../controllers/notice_view_state.dart';
import '../controllers/notices_controller.dart';
import '../widgets/app_menu_button.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_skeleton_list.dart';
import '../widgets/notice_state_view.dart';

/// The whole app: notices, opened in place, with loading, empty and error
/// states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // unwrapPrevious: a full reload (Retry) shows skeletons, then the list
    // or the error. Pull to refresh never enters loading, so it keeps the
    // list on screen.
    final async = ref.watch(noticesControllerProvider).unwrapPrevious();
    final feed = async.value;
    final hasNotices = feed?.notices.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(LocaleKeys.notices_title)),
        actions: [
          if (hasNotices) const _MarkAllReadButton(),
          const AppMenuButton(),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch ((feed, async.isLoading)) {
            (final NoticeFeed feed, _) => _NoticeList(
              key: const ValueKey('list'),
              feed: feed,
            ),
            (null, true) => const NoticeSkeletonList(key: ValueKey('loading')),
            (null, false) => _ErrorView(
              key: const ValueKey('error'),
              error: async.error,
            ),
          },
        ),
      ),
    );
  }
}

class _MarkAllReadButton extends ConsumerWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(unreadCountProvider.select((n) => n > 0));
    final onPressed = hasUnread ? () => _markAllRead(context, ref) : null;
    final label = context.tr(LocaleKeys.notices_mark_all_read);

    if (context.prefersCompactActions) {
      return IconButton(
        onPressed: onPressed,
        tooltip: label,
        icon: const Icon(Icons.done_all_rounded),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }

  static Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final snack = _RetrySnack.of(context, LocaleKeys.feedback_mark_all_failed);
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();
    if (ok) return;
    snack.show(
      onRetry: () {
        if (context.mounted) _markAllRead(context, ref);
      },
    );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({super.key, required this.feed});

  final NoticeFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (feed.notices.isEmpty) {
      return RefreshIndicator(
        onRefresh: () =>
            _refresh(context, ref, hasNotices: feed.notices.isNotEmpty),
        child: NoticeStateView(
          icon: Icons.campaign_outlined,
          title: context.tr(LocaleKeys.empty_none_title),
          message: context.tr(LocaleKeys.empty_none_message),
        ),
      );
    }

    final notices = ref.watch(visibleNoticesProvider);
    final filter = ref.watch(selectedNoticeFilterProvider);
    final expandedId = ref.watch(expandedNoticeIdProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = context.contentGutter(constraints.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NoticeFilterBar(gutter: gutter),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    _refresh(context, ref, hasNotices: feed.notices.isNotEmpty),
                child: notices.isEmpty
                    ? _FilterEmptyView(filter: filter)
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          context.spacing.xs,
                          gutter,
                          context.spacing.xl,
                        ),
                        itemCount: notices.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: context.spacing.sm),
                        itemBuilder: (context, index) {
                          final notice = notices[index];
                          return NoticeCard(
                            key: ValueKey(notice.id),
                            notice: notice,
                            serverTime: feed.serverTime,
                            expanded: notice.id == expandedId,
                            onTap: () => _open(context, ref, notice),
                            onAttachmentTap: (url) => _copyLink(context, url),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Opens (or closes) the notice in place and marks it read straight away.
  static void _open(BuildContext context, WidgetRef ref, Notice notice) {
    ref.read(expandedNoticeIdProvider.notifier).toggle(notice.id);
    if (!notice.isRead) _markRead(context, ref, notice.id);
  }

  static Future<void> _markRead(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final snack = _RetrySnack.of(context, LocaleKeys.feedback_mark_read_failed);
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(id);
    if (ok) return;
    snack.show(
      onRetry: () {
        if (context.mounted) _markRead(context, ref, id);
      },
    );
  }

  static Future<void> _refresh(
    BuildContext context,
    WidgetRef ref, {
    required bool hasNotices,
  }) async {
    final snack = _RetrySnack.of(
      context,
      hasNotices
          ? LocaleKeys.feedback_refresh_failed
          : LocaleKeys.feedback_refresh_failed_empty,
    );
    final ok = await ref.read(noticesControllerProvider.notifier).refresh();
    if (ok) return;
    snack.show(
      onRetry: () {
        if (context.mounted) _refresh(context, ref, hasNotices: hasNotices);
      },
    );
  }

  static Future<void> _copyLink(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.tr(LocaleKeys.notices_link_copied);
    final width = context.snackBarWidth;
    await Clipboard.setData(ClipboardData(text: url));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), width: width));
  }
}

class _FilterEmptyView extends StatelessWidget {
  const _FilterEmptyView({required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) => filter == NoticeFilter.unread
      ? NoticeStateView(
          icon: Icons.done_all_rounded,
          title: context.tr(LocaleKeys.empty_caught_up_title),
          message: context.tr(LocaleKeys.empty_caught_up_message),
        )
      : NoticeStateView(
          icon: Icons.inbox_outlined,
          title: context.tr(LocaleKeys.empty_category_title),
          message: context.tr(LocaleKeys.empty_category_message),
        );
}

class _ErrorView extends ConsumerWidget {
  const _ErrorView({super.key, required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = error is NoticeFailure
        ? (error! as NoticeFailure).kind
        : NoticeFailureKind.unknown;

    return NoticeStateView(
      tone: NoticeStateTone.error,
      icon: Icons.warning_amber_rounded,
      title: context.tr(LocaleKeys.error_title),
      message: kind == NoticeFailureKind.offline
          ? context.tr(LocaleKeys.error_offline)
          : context.tr(LocaleKeys.error_server),
      actionLabel: context.tr(LocaleKeys.error_retry),
      onAction: ref.read(noticesControllerProvider.notifier).retry,
    );
  }
}

/// A failure snackbar (refresh or save) with Retry. Its text is resolved before the
/// save starts, so no BuildContext is used after the await.
class _RetrySnack {
  const _RetrySnack(
    this._messenger,
    this._message,
    this._retryLabel,
    this._width,
  );

  factory _RetrySnack.of(BuildContext context, String messageKey) =>
      _RetrySnack(
        ScaffoldMessenger.of(context),
        context.tr(messageKey),
        context.tr(LocaleKeys.feedback_retry),
        context.snackBarWidth,
      );

  final ScaffoldMessengerState _messenger;
  final String _message;
  final String _retryLabel;
  final double? _width;

  static const displayDuration = Duration(seconds: 8);

  void show({required VoidCallback onRetry}) => _messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(_message),
        width: _width,
        duration: displayDuration,
        // Snackbars with an action never time out unless persist is false.
        persist: false,
        showCloseIcon: true,
        actionOverflowThreshold: 0.6,
        action: SnackBarAction(label: _retryLabel, onPressed: onRetry),
      ),
    );
}
