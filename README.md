# Notice 101

A single-screen notice board for students, built as the take-home task for the
10 Minute School **Junior Product Engineer (Flutter)** role.

Unread notices stand out. Tapping one opens it in place and marks it read
straight away. If the save fails, the notice goes back to unread and a snackbar
offers Retry.

| Notices | Opened in place | Save failed (rollback) |
|---|---|---|
| ![](docs/screenshots/02_notices.png) | ![](docs/screenshots/03_notice_opened.png) | ![](docs/screenshots/04_save_failed_rollback.png) |

| Loading | Empty | Error |
|---|---|---|
| ![](docs/screenshots/01_loading.png) | ![](docs/screenshots/07_empty.png) | ![](docs/screenshots/08_error.png) |

| All caught up | Bangla + dark mode | After Retry |
|---|---|---|
| ![](docs/screenshots/05_all_caught_up.png) | ![](docs/screenshots/06_bangla_dark.png) | ![](docs/screenshots/09_recovered.png) |

- Screen recording (31 s): [`docs/demo_ios.mp4`](docs/demo_ios.mp4)
- The same screens on an Android phone: [`docs/screenshots/android/`](docs/screenshots/android/)

## How to run

Requires Flutter stable 3.47+ (Dart 3.13).

```bash
flutter pub get
flutter run
```

Generated code is committed, so a fresh clone runs as is. To regenerate it:

```bash
dart run build_runner build --delete-conflicting-outputs
dart run easy_localization:generate -S assets/translations -f keys \
  -o locale_keys.g.dart -O lib/core/l10n
```

Checks:

```bash
flutter analyze
flutter test          # 19 unit + 12 widget tests
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/demo_test.dart -d DEVICE_ID
```

### Showing each state

| State | How |
|---|---|
| Loading | Every load takes 5 s, so the skeletons stay visible. |
| Empty | Comment out the marked line in `MockNoticeApiAdapter._listResponse`, or ⋮ → *Mock API switches* → *Serve an empty list* → *Reload notices*. |
| Error | Turn off the internet and open the app, then turn it back on and tap **Retry**. Or ⋮ → *Mock API switches* → *Fail the next load*. |
| Rollback | ⋮ → *Mock API switches* → *Fail the next save*, then open an unread notice or tap *Mark all read*. |

The switches appear only in debug builds, and each failure fires once.

## What's built

- All / Unread filter chips, an unread count badge and pull to refresh.
- Optimistic mark-as-read on open and **Mark all read**, both with rollback and
  a Retry snackbar. Double taps are ignored while a save is in flight.
- Read state survives an app restart.
- Loading skeletons, empty, error with Retry, and "You're all caught up".
- Bonus: category chips and an attachment chip that copies the link.
- English and Bangla (including Bangla numerals), light and dark themes.

## Key decisions

- **Clean architecture per feature** (`features/notices/{data,domain,presentation}`).
  The domain declares the repository interface and `main.dart` plugs in the
  data implementation, so screens never import `data/` and tests swap in a
  fake with one override.
- **Mock API as a Dio `HttpClientAdapter`.** The app makes real Dio requests,
  so parsing and error mapping are the code a real backend would use. It
  checks connectivity first, so turning off the internet really fails.
- **Optimistic updates live in `NoticesController`.** On failure it rolls back
  only the ids that call changed, so a failed "Mark all read" doesn't touch
  notices that were already read. Read ids are saved locally only after a
  save succeeds.
- **The opened notice stays visible under "Unread"** so it doesn't vanish
  while being read. Changing the filter closes it.
- **Relative times use `server_time`** from the response, not the device
  clock. `published_at` in the mock JSON is full ISO-8601 so "Yesterday" and
  weekday labels work.
- **Riverpod 3:** automatic retry is off so errors wait for the user, and the
  screen uses `unwrapPrevious()` so Retry shows skeletons, not stale data.
- **Accessibility:** unread is shown with a "New" label, bold title and
  border, not colour alone. Screen readers hear the read state and the
  unread count.
- **Responsive:** content sits in a centred 720 px column on tablets, chips
  scroll sideways instead of wrapping, and "Mark all read" becomes an icon
  when space is tight. Widget tests check phone, landscape, tablet and
  desktop sizes at 1x and 2x text.
- **Performance:** start-up work runs in parallel, formatters are cached per
  language, and read cards avoid an `Opacity` layer. On a budget Android
  phone, frames average 2.0 ms build and 8.1 ms raster
  (`integration_test/perf_test.dart`).

## What I cut

- **Swipe to mark read/unread with undo.** The API has no "mark unread"
  endpoint.
- **Opening attachment links.** The chip copies the link instead of adding
  `url_launcher` for fictional URLs.
- **Golden tests.** Unit, layout and integration tests cover the logic and
  the UI instead.

## With more time

- Swipe actions with undo and an unread endpoint.
- Queue failed saves and replay them when the connection returns.
- Golden tests for each state in light/dark and EN/BN.
- Pagination and push-notification deep links (go_router is in place).
- A bundled Bangla font for consistent rendering on Android.
- CI running analyze, format and tests on every push.

## AI usage

I used Claude Code throughout. Every prompt is listed one by one in
[`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md), along with what I reviewed and
the bugs that review caught.
