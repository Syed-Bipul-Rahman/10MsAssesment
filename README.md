# Notice 101

A single-screen notice board for students. It's the take-home task for the
10 Minute School **Junior Product Engineer (Flutter)** role.

Students see school notices. Unread ones stand out, and tapping one opens it
in place and marks it read straight away. If the save fails, the notice goes
back to unread and a snackbar offers Retry.

| Notices | Opened in place | Save failed (rollback) |
|---|---|---|
| ![](docs/screenshots/02_notices.png) | ![](docs/screenshots/03_notice_opened.png) | ![](docs/screenshots/04_save_failed_rollback.png) |

| Loading | Empty | Error |
|---|---|---|
| ![](docs/screenshots/01_loading.png) | ![](docs/screenshots/07_empty.png) | ![](docs/screenshots/08_error.png) |

| All caught up (Unread filter) | Bangla + dark mode | After Retry |
|---|---|---|
| ![](docs/screenshots/05_all_caught_up.png) | ![](docs/screenshots/06_bangla_dark.png) | ![](docs/screenshots/09_recovered.png) |

Android phone screenshots of the same screens: [`docs/screenshots/android/`](docs/screenshots/android/)

Screen recording (31 s, iPhone 17 simulator, no sound): [`docs/demo_ios.mp4`](docs/demo_ios.mp4)

## How to run

Requires Flutter stable 3.47+ (Dart 3.13).

```bash
flutter pub get
flutter run                 # any iOS simulator or Android device
```

Generated code (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) is
committed so a fresh clone runs straight away. To regenerate it:

```bash
dart run build_runner build --delete-conflicting-outputs
dart run easy_localization:generate -S assets/translations -f keys \
  -o locale_keys.g.dart -O lib/core/l10n
```

Checks:

```bash
flutter analyze                     # no issues
dart format --set-exit-if-changed lib test integration_test
flutter test                        # 19 unit + 12 widget tests
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/demo_test.dart -d DEVICE_ID   # demo + screenshots
```

Frame timings on a device (profile mode; the summary is written to
`build/integration_response_data.json`):

```bash
flutter drive --profile --no-dds --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_test.dart -d DEVICE_ID
```

### Showing each state

| State | How |
|---|---|
| Loading | Every load takes 5 s on purpose, so the skeletons stay visible. |
| Empty | Comment out the marked line in `MockNoticeApiAdapter._listResponse`, **or** ⋮ → *Mock API switches* → *Serve an empty list* → *Reload notices*. |
| Error | Turn off Wi-Fi/data and open the app (or tap *Reload notices*). Turn it back on and tap **Retry**. You can also use ⋮ → *Mock API switches* → *Fail the next load*. |
| Rollback | ⋮ → *Mock API switches* → *Fail the next save*, then open an unread notice (or tap *Mark all read*). |

The switches only appear in debug builds. Each failure fires once, then
turns itself off. Nothing fails at random.

## What's built

**Must have**
- Notices load through a repository from a mock API (a Dio adapter reading
  `assets/mock/notices.json`, answering after 5 s).
- **All / Unread** filter chips, an unread count badge and pull to refresh.
- Tapping a notice expands it in place and marks it read at once. The badge
  counts down immediately.
- **Mark all read**, also optimistic.
- Both saves roll back if the mock save fails: the notice goes back to
  unread and a snackbar says "Couldn't mark as read · RETRY". No raw error
  text is ever shown.
- Double taps are ignored while a save is in flight.
- Read state survives an app restart (SharedPreferences).
- Loading skeletons, an empty state, an error state with Retry, and "You're
  all caught up" when the Unread filter is empty.

**Bonus**
- Category chips (Exams, Classes, General).
- An attachment chip when a notice has a link. Tapping it copies the link.

**Also**
- English and Bangla via easy_localization, including Bangla numerals
  ("৪০ মিনিট আগে"). The language can be switched from the ⋮ menu.
- Light and dark themes (system default, switchable). All colours and
  spacing come from the theme.

## Key decisions

- **Architecture: `features/notices/{data,domain,presentation}`.** The
  domain holds the entities (freezed), `NoticeFailure` and the
  `NoticeRepository` interface. Its provider throws unless overridden, and
  `main.dart` (the composition root) plugs in the data-layer implementation.
  So the screens never import `data/`, and tests can swap in a fake
  repository with one override.
- **Mock API as a Dio `HttpClientAdapter`.** The app makes real Dio
  requests, so the remote data source, JSON parsing (freezed +
  json_serializable) and error mapping are the same code a real backend
  would use. Only the adapter would be deleted. It covers all four endpoints
  in the brief and keeps read flags in memory, so the next GET reflects a
  save.
- **"Turn off the internet" really works.** The adapter checks
  connectivity_plus first and fails like a real request when offline, even
  though no server is involved.
- **Read state on two levels.** The mock server keeps flags in memory. The
  repository saves read ids to SharedPreferences only *after* a save
  succeeds, and merges them into every fetch (a notice counts as read if
  either side says so). A rolled-back save is therefore never persisted.
- **Optimistic updates live in one place** (`NoticesController`). It
  updates state first, then saves. On failure it rolls back **only the ids
  that call changed**, so "Mark all read" doesn't turn notices that were
  already read back to unread. The methods return `bool` instead of
  throwing, and the screen turns `false` into a Retry snackbar.
- **Double-tap protection:** a set of ids with a save in flight, plus a flag
  for "Mark all read". A refresh that lands mid-save keeps those ids read.
- **The opened notice stays visible under "Unread"** even though opening it
  marked it read. Otherwise it would vanish while the student is reading.
  Changing the filter closes it.
- **Relative times use the response's `server_time`**, not the device
  clock, so "2 h ago" is right even if the phone's clock is off. That's also
  why I changed `published_at` in the mock JSON from time-only to full
  ISO-8601: "Yesterday" and "Mon" need a date.
- **Riverpod 3 specifics.** Automatic retry is turned off in `ProviderScope`,
  so a failed load shows the error and waits for the user. The screen reads
  `unwrapPrevious()`, so Retry shows skeletons rather than stale data.
  Pull to refresh keeps the list and shows a snackbar if it fails.
- **Accessibility:** unread doesn't rely on colour. It uses a "New" text
  label, a bold title and a stronger border, while read cards fade back.
  Cards report their expanded state and read/unread to screen readers, and
  the badge reads "6 unread notices".
- **Responsive layout.** On tablets and desktops the list, chips, skeletons
  and snackbars share one centred 720 px column, but the scroll area stays
  full width so scrolling and pull to refresh work anywhere. The chips sit
  on one row that scrolls sideways instead of wrapping, and "Mark all read"
  becomes an icon when the app bar is too narrow for the current text size.
  Widget tests render the screen on a small phone, a phone in landscape, a
  tablet and a desktop at 1x and 2x text (and Bangla at 2x) and fail on any
  overflow.
- **Performance.** Start-up runs SharedPreferences, translations and date
  data in parallel. Number and date formatters are cached per language
  rather than rebuilt for every card. The skeleton pulse is a single
  `FadeTransition`, so it repaints without rebuilding, and the "Mark all
  read" button only rebuilds when the unread count crosses zero. Read
  notices dim their icon with translucent colours instead of an `Opacity`
  layer, which saves an offscreen pass per card.
- **Measured on a budget phone** (Realme RMX3930, Android 16, profile
  mode) with `integration_test/perf_test.dart`: scrolling, opening notices
  and switching filters over 296 frames averaged 2.0 ms build and 8.1 ms
  raster per frame (90th percentile 3.2 ms and 10.5 ms). Removing the
  `Opacity` layer cut the 99th percentile raster time from 17.9 ms to
  14.8 ms.

## What I cut

- **Swipe to mark read/unread with undo** (bonus). The API in the brief has
  no "mark unread" endpoint, and inventing one felt out of scope.
- **Opening attachment links.** The chip copies the link instead, to avoid
  adding `url_launcher` for fictional URLs.
- **Golden tests.** The 19 unit tests cover the logic (optimistic update,
  rollback, double tap, mark-all partial rollback, persistence across
  restart, failure mapping), the layout tests cover screen sizes and text
  scale, and the integration test drives the real UI end to end.

## With more time

- Swipe actions with undo, plus a `POST /notices/{id}/unread` endpoint.
- Queue failed saves and replay them when the connection returns, instead
  of asking the user to retry.
- Golden tests for each state in light/dark and EN/BN.
- Pagination and real push-notification deep links (go_router is already in
  place for that).
- Bundle a Bangla font (e.g. Hind Siliguri) so Bangla text looks the same on
  every Android device.
- CI running `analyze`, `format` and `test` on every push.

## Project layout

```
lib/
  main.dart                      composition root (overrides, easy_localization)
  app.dart                       MaterialApp.router, themes
  core/
    debug/                       mock failure switches (debug only)
    l10n/                        generated LocaleKeys, Bangla numerals
    router/                      go_router
    storage/                     SharedPreferences provider
    theme/                       palette, light/dark, spacing tokens
  features/notices/
    domain/                      entities, NoticeFailure, repository contract
    data/                        DTOs, Dio mock adapter, data sources, repo impl
    presentation/                controllers, screen, widgets
assets/mock/notices.json         12 bilingual notices
assets/translations/{en,bn}.json
test/                            unit tests (data + controller) and layout tests
integration_test/demo_test.dart  scripted demo that captures the screenshots
integration_test/perf_test.dart  frame timing check for scrolling, opening and filtering
```

## AI usage

I used Claude Code (Anthropic) throughout. Every prompt I gave it is listed,
one by one, in [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md), along with what
I reviewed and the bugs that review found.
