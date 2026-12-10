import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notices/data/notice_data_providers.dart';
import 'features/notices/domain/repositories/notice_repository.dart';

/// Composition root: the only place that knows which data-layer classes
/// back the domain contracts.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (prefs, _, _) = await (
    SharedPreferences.getInstance(),
    EasyLocalization.ensureInitialized(),
    initializeDateFormatting(),
  ).wait;

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        // Riverpod 3 retries failed providers by default. A failed load
        // should show the error state and wait for the user's Retry.
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticeRepositoryProvider.overrideWith(
            (ref) => ref.watch(noticeRepositoryImplProvider),
          ),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
