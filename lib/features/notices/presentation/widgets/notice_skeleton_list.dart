import 'package:flutter/material.dart';

import '../../../../core/layout/responsive.dart';
import '../../../../core/theme/app_spacing.dart';

/// Placeholder rows shown while notices load, gently pulsing.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.noticeColors.skeleton;

    Widget bar({required double widthFactor, required double height}) =>
        FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(spacing.radiusPill),
            ),
          ),
        );

    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: FadeTransition(
        opacity: _pulse,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = context.contentGutter(constraints.maxWidth);
            final rowExtent = _tileSize + spacing.md;
            return ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: gutter,
                vertical: spacing.lg,
              ),
              itemCount: (constraints.maxHeight / rowExtent).ceil(),
              separatorBuilder: (_, _) => SizedBox(height: spacing.md),
              itemBuilder: (_, _) => Row(
                children: [
                  Container(
                    width: _tileSize,
                    height: _tileSize,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(spacing.radiusMd),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(widthFactor: 1, height: 12),
                        SizedBox(height: spacing.sm),
                        bar(widthFactor: 0.6, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static const _tileSize = 44.0;
}
