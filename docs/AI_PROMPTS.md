# AI usage log

Tool: **Claude Code** (Anthropic), run in the terminal against this repo.

Below is every prompt I gave, in order, followed by what I checked and
changed myself.

---

### Prompt 1

> clone https://github.com/Syed-Bipul-Rahman/10MsAssesment/ and convert bloc to provider

The repo actually used GetX, not BLoC, and the AI pointed this out. It
converted GetX to Provider. That work became irrelevant once I shared the
brief (which asks for Riverpod), so it's kept only on the local branch
`archive/provider-migration` and isn't part of this submission.

### Prompt 2

> this project will be our assestsment for a job application. can you setup this project to allign their goal?
>
> *[pasted: the 10 Minute School "Junior Product Engineer (Flutter)" job post]*
>
> *[attached: `Assessment Brief.pdf`, the Notice 101 brief with wireframes and mock data]*

This produced the app in this repo: the Riverpod/go_router/dio/freezed/
easy_localization setup, the domain/data/presentation layers, the Dio mock
API, the theme, the translations, the tests and the scripted demo used for
the screenshots and video.

### Prompt 3

> run on both simulator and connected android phone

### Prompt 4

> can you run the app on collected phone?

### Prompt 5

> ask for allow I will alow it

### Prompt 6

> is it ready to sent them?

### Prompt 7

> yes rename bundle id and push, also change launcher icon and app icon because currently showing old launching image

Renamed the app to `com.bipul.notice101` on iOS and Android, and replaced
the old app's icon and splash with a Notice 101 bell, generated with
`flutter_launcher_icons` and `flutter_native_splash`.

### Prompt 8

> give me command to allow. I will run and allow it

### Prompt 9

> in their screen example they show a snackbar with retry button. but our failed snackbar dont have it. can you work for it. and the snackbar delay should be more than currently it have.

The save failures already had Retry. The pull-to-refresh failure did not,
so it now uses the same Retry snackbar. Failure snackbars stay up for 8 s
and have a close button. A snackbar with an action no longer closes on its
own in current Flutter, so `persist: false` is set to keep the timer.

### Prompt 10

> take the recording from the connected android phone

### Prompt 11

> navigation is not looks real. I will record manually and will sent to you . push without recording now. just push with screenshots.

### Prompt 12

> work on optimization and responsivness
>
> donot put extra unnecessery comments in any file.
>
> follow best practice

Wrote layout tests first (small phone, landscape, tablet, desktop, at 1x
and 2x text, plus Bangla at 2x). They found an app bar overflow at large
text, cards stretching to 1568 px on desktop, and chips wrapping onto five
rows. Fixed with a centred 720 px content column, a sideways-scrolling chip
row and an icon "Mark all read" on narrow screens. Start-up now runs its
setup in parallel, and number and date formatters are cached.

### Prompt 13

> connected

Ran a profile-mode frame timing test on the phone. It pointed at raster
time, so the `Opacity` on read notice icons was replaced with translucent
colours, which cut the 99th percentile raster time from 17.9 ms to 14.8 ms.

### Prompt 14

> now run and test on connected ios

Ran the demo on the iPhone simulator. The real iPhone needs a signing team
that isn't set up in Xcode yet.

### Prompt 15

> *[screenshot: Bangla, dark mode, empty list, refresh-failed snackbar with
> Retry on its own row]* is it expected?

Two bugs. The message said "showing your saved notices" when there were
none, so an empty list now gets its own message. The Bangla Retry label and
close button took more than a quarter of the width, which pushed Retry onto
its own row. A higher `actionOverflowThreshold` keeps it inline, and a
widget test covers both.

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
