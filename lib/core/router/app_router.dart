import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/notices/presentation/screens/notices_screen.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const notices = '/';
}

/// The app is one screen today. go_router is set up anyway so deep links
/// (for example from a push notification) can be added without rework.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => GoRouter(
  initialLocation: AppRoutes.notices,
  routes: [
    GoRoute(
      path: AppRoutes.notices,
      builder: (context, state) => const NoticesScreen(),
    ),
  ],
);
