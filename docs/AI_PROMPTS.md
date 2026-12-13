# AI usage log

Tool: **Claude Code** (Anthropic), run in the terminal against this repo.

Below are the prompts I gave, in order. Under each one is what came out of
it and what I checked or changed myself.

---

### Prompt 1

> Act as a Senior Flutter Engineer. Build a complete, production-ready Flutter application based on the following technical and architectural requirements, derived from the assessment brief for a single-screen Notice Board app.
>
> **Key Requirements & Tech Stack**
>
> 1. **Stack & Core Packages**:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Flutter (latest stable) & Dart 3.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- State Management: `flutter_riverpod` with `riverpod_annotation` (code generation).\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Routing: `go_router`.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Network & Data: `dio` (with mock adapter or fake service) and `freezed` for immutable data models.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Localization: `easy_localization` (English `en` and Bangla `bn`). No hardcoded UI strings.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Local Persistence: `shared_preferences` or `hive` to save read flags across restarts.
>
> 2. **Project Structure (Feature-First Architecture)**:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Organize by features: `lib/features/notices/{data, domain, presentation}`.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Directives: Presentation layer (widgets/controllers) MUST NOT directly import the data layer; all interactions go through repositories/domain abstractions.
>
> 3. **Core Features & Flow**:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- **Single Screen Notice Board**:\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- Filter tabs/chips: `All` and `Unread` (with an unread count badge), plus optional category filter chips (`Classes`, `Exams`, `General`).\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- "Mark all read" action button.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- **In-place Notice Expansion**: Tapping a notice expands the card in place to display the full body. There is no separate detail screen.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- **Optimistic UI Updates**: Tapping an unread notice marks it read immediately and decrements the unread count.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- **Rollback on Error**: If a mock save API fails, roll back the item's state to unread, update the badge, and display a Snackbar with a "Retry" button. Protect against double-tapping.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- Local storage keeps read flags persistent across app restarts.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- Support Pull-to-Refresh.
>
> 4. **UI/UX & States**:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- **Visual Hierarchy**: Unread notices stand out clearly (using badges/borders, not relying on color alone). Read notices fade into the background.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- **Theme & Colors**:\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- Light and Dark modes using Theme Context.\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- Palette hints: Primary `#0891B2`, Background/Surface `#E6F6FA`, Dark text `#0F2530`, Error/Badge `#E5484D`.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- **Mandatory App States**:\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- *Loading State*: Skeleton placeholders (Mock API must simulate a 5-second delay to verify skeletons).\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- *Empty State*: Friendly empty view (e.g., "You're all caught up" when filtering unread, or "No notices yet").\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- *Error State*: Connection/load failure view with a "Retry" button.
>
> 5. **Mock API & Debug Tools**:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Implement a fake API / Dio adapter returning the 12 sample notices (in both English and Bangla).\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Mock API Endpoints:\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- `GET /notices` (optional `?filter=unread`)\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- `POST /notices/{id}/read`\
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;\- `POST /notices/read-all`\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Include a small **Debug Switch / Toggle** in the app to simulate a failed API response on load or save to easily test error states and rollback behavior.
>
> **Execution Instructions for Claude Code**
>
> 1. Set up the project directory structure, dependencies in `pubspec.yaml`, and localization files (`assets/translations/en.json` and `bn.json`).
> 2. Generate all required Freezed models and Riverpod providers using code generation (`dart run build_runner build --delete-conflicting-outputs`).
> 3. Implement the Data Layer (Mock JSON, Repository, Local Persistence).
> 4. Implement the Domain/Presentation Layer (StateNotifier/AsyncNotifier providers, Clean Architecture UI widgets).
> 5. Ensure `flutter analyze` passes clean and format all Dart code (`dart format .`).
> 6. Create a comprehensive `README.md` containing:\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Setup & Run instructions.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Key architectural decisions.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- Trade-offs / what was cut.\
> &nbsp;&nbsp;&nbsp;&nbsp;\- AI Usage Log template.

I wrote this spec from the assessment brief before starting, so the first
pass had the stack and structure I wanted: `flutter_riverpod` with code
generation, `go_router`, `dio`, `freezed`, `easy_localization` and
`shared_preferences`, and `lib/features/notices/` split into `data`,
`domain` and `presentation`. The mock Dio adapter serves the three
endpoints, including `?filter=unread`, from 12 bilingual notices in
`assets/mock/notices.json`, with a 5-second load delay.

Where the result differs from the spec, on purpose:

\- **Notifiers, not `StateNotifier`.** `StateNotifier` is legacy in Riverpod 3, so the feed is a generated `AsyncNotifier` (`NoticesController`) and the filters are small generated providers.\
\- **`shared_preferences`, not `hive`.** Read flags are a set of ids, so a key-value store is enough.\
\- **How presentation stays off the data layer.** `noticeRepositoryProvider` lives in `domain/` and throws until `main.dart` overrides it with the implementation from `data/`. No file under `presentation/` imports `data/`.\
\- **Shared code sits in `lib/core/`** (router, theme, storage, l10n, debug), outside the feature folder.\
\- **Debug switches only in debug builds.** They arm a single failed load or save, or an empty feed, instead of failing at random, and are hidden in release builds.\
\- **No AI Usage Log template in the README.** Its "AI usage" section links to this file instead.

### Prompt 2

> run on both simulator and connected android phone

### Prompt 3

> in their screen example they show a snackbar with retry button. but our failed snackbar dont have it. can you work for it. and the snackbar delay should be more than currently it have.

The save failures already had Retry. The pull-to-refresh failure did not,
so it now uses the same Retry snackbar. Failure snackbars stay up for 8 s
and have a close button. A snackbar with an action no longer closes on its
own in current Flutter, so `persist: false` is set to keep the timer.

### Prompt 4

> work on optimization and responsivness
>
> donot put extra unnecessery comments in any file.

Wrote layout tests first (small phone, landscape, tablet, desktop, at 1x
and 2x text, plus Bangla at 2x). They found an app bar overflow at large
text, cards stretching to 1568 px on desktop, and chips wrapping onto five
rows. Fixed with a centred 720 px content column, a sideways-scrolling chip
row and an icon "Mark all read" on narrow screens. Start-up now runs its
setup in parallel, and number and date formatters are cached.

Then ran a profile-mode frame timing test on the phone. It pointed at raster
time, so the `Opacity` on read notice icons was replaced with translucent
colours, which cut the 99th percentile raster time from 17.9 ms to 14.8 ms.

### Prompt 5

> there is a issue on snackbar, it  is broken and showing unnecessery blank space between texts

Two bugs. The message said "showing your saved notices" when there were
none, so an empty list now gets its own message. The Bangla Retry label and
close button took more than a quarter of the width, which pushed Retry onto
its own row. A higher `actionOverflowThreshold` keeps it inline, and a
widget test covers both.

### Prompt 6

> on ios simulator

Fresh install and launch on the iPhone simulator.

### Prompt 7

> should we push as it is with current readme.md? I think we have reduce
> unnecessery data from readme file and we can also exclude some
> unwanted/unnecessry file from git

Cut the README from 216 to about 130 lines, keeping what the brief asks for
(how to run, key decisions, what was cut, what's next, AI usage). Removed the
unused `web/` platform folder, since the app targets iOS and Android only.

### Prompt 8

> remove android screenshots and push

Removed the Android screenshot folder (the brief asks for one phone) and
pushed.

### Prompt 9

> organize the readme.md with given screenshots

### Prompt 10

> currently the video looks like *[screenshot: the README shows the
> recording only as a `docs/demo_ios.mp4` link]* not rendered like images,
> we have to render it too.

GitHub doesn't play an MP4 stored in the repo inside a README, it only
shows a link. Added an animated GIF preview (`docs/demo_ios.gif`, 300 px,
12 fps, 1.4 MB) made from the same recording. It plays inline like the
screenshots and links to the full-quality MP4.

---

## What I reviewed and fixed

I didn't take generated code on trust. Running the tests and the real app
caught these problems, which were then fixed:

1. **Stale list on Retry.** Riverpod 3 keeps the previous data inside a
   reload's loading/error states, so "Reload" showed the old list instead of
   skeletons, and a failed reload never showed the error screen. Found by a
   unit test (`retry from a loaded list shows skeletons, then the error`).
   Fixed by having the screen read `unwrapPrevious()`.
2. **"You're all caught up" never appeared** after opening a notice. The
   opened notice is deliberately kept visible under the Unread filter, but
   it stayed open after the filter changed. The opened notice now closes
   when the filter changes (covered by a test).
3. **Half-translated screen after switching to Bangla.** `const` widgets
   using `'key'.tr()` without a `BuildContext` didn't rebuild, so the app bar
   stayed in English. Switched to `context.tr(...)`, which depends on the
   locale.
4. **BuildContext used after `await`** in the snackbar helpers (analyzer
   lint). Strings are now resolved before the save starts.
5. **Filter chips not aligned** with the cards (a `Wrap` sized to its
   content inside a centred `Column`).
6. **Android build config** was too old for current Flutter (Gradle 8.12,
   AGP 8.9.1, Kotlin 2.1.0). Bumped to 8.14.1 / 8.11.1 / 2.2.20.
7. Riverpod 3 **retries failed providers automatically** by default, which
   would hide the error state. Turned off in `ProviderScope`.

I can explain every file and decision in this repo. The reasoning is in the
README under "Key decisions".
