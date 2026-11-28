# Waslt

Flutter app for plumbing and car assistance inside Dar Misr Al Andalus, Phase 2.

## Implemented — resident request slice

- Material 3 home, service selection and GoRouter navigation.
- Egyptian Arabic resident interface (`ar_EG`) with right-to-left navigation, Arabic framework controls, validation, request history, dates and building numbers. Categories are «تصليح العربية» and «سبّاك». App launcher name is «وصلت».
- Car assistance and plumbing request forms with building number, entry instructions, problem description and inside-compound confirmation. New requests are limited to Phase 2; historical local records remain readable.
- Phase 2 building plan bundled as a losslessly encoded WebP. Its decoded pixels match the supplied PNG. It is a reference image, not GPS navigation or tappable building polygons.
- New Phase 2 requests offer Gates 1 and 2, following the resident's confirmed compound information, or leave the gate unspecified. Older saved Gate 4 and maintenance-gate values remain readable with Arabic labels. The reference image may show other labels; its building catalogue and coordinates still require verification.
- Building number entry accepts English, Arabic and Persian digits. It does not assume the highest label equals the building count or restrict residents to an unverified building catalogue.
- Drift SQLite schema, transactions, request streams, request details, cancellation and activity records.
- Resident form preserves inputs on save failure and prevents repeat taps during submission.
- Requests are **local only**. No provider is dispatched and no money is collected.

## Validation status — 24 November 2026

- **Flutter 3.50.0 / Dart 3.14.0:** installed and running.
- **Package resolution:** completed; pubspec.lock included.
- **Drift generation:** completed; generated database included.
- **Flutter analyzer:** no issues found.
- **Flutter tests:** 10/10 passed, including resident booking, invalid form, SQLite persistence after close/reopen, cancellation and validation.
- **Dart smoke tests:** 25/25 passed.
- Android/iOS host projects are included. Device integration tests and native release builds have not been run; this Linux host has no Android emulator or Xcode.
- Flutter's initial auto-detection metadata probe was blocked by automatic review. Inspection identified its CI detector; setting explicit CI mode prevents the probe entirely. All subsequent Flutter commands used that safer mode and passed.
- Generator warns that its transitive analyzer supports an older language version than this SDK. Generated code nevertheless compiles, passes analysis and all current tests. Do not force dependency overrides solely to hide the warning.

## Stack

Dart, Flutter Material 3, Riverpod, GoRouter, Drift. Requested integration packages are declared and resolved in pubspec.lock. Firebase, Paymob, background processing, analytics and live payments remain disabled/unimplemented. Flutter 3.50 uses the Material 3 widgets through its recommended material_ui package import.

## Setup

Use Flutter 3.50.0 stable (pinned in `.fvmrc`). On a trusted development machine:

```bash
git clone https://github.com/AsmaaShehataa/Waslt.git
cd Waslt
bash scripts/bootstrap.sh
bash scripts/verify.sh
flutter run
```

Bootstrap can regenerate Android/iOS host projects, resolve packages and generate Drift code. The current platform projects, generated database and resolved lockfile are already included. Android requires an SDK/emulator; iOS builds require macOS/Xcode. `com.waslt` is a provisional development bundle identifier.

The current workspace has a downloaded SDK at `/workspace/toolchains/flutter`; `source scripts/env.sh` adds it to PATH. Flutter bootstrap, analysis and the headless test suite have passed.

Dependency-free tests (no Flutter initialization):

```bash
source scripts/env.sh # only for this workspace; otherwise use your own Dart installation
bash scripts/smoke.sh
```

Native integration test, after setup:

```bash
flutter test integration_test -d <device-id>
```

## Source

- `lib/app.dart`: home, navigation and zoomable Phase 2 map.
- `lib/core/egyptian_arabic.dart`: resident labels, Arabic digits, local dates and legacy-record display mapping. Language changes do not rewrite stored identifiers or migrate the database.
- `lib/features/requests/`: request validation, forms, list and details.
- `lib/data/waslt_database.dart`: Drift tables and transactional repository operations.
- `lib/data/providers.dart`: Riverpod database lifecycle and reactive queries.
- `test/`: widget, validation and database tests.
- `tool/`: executable dependency-free checks.
- `docs/ENVIRONMENT_STATUS.md`: exact check results and known limits.

## No-charge development

No paid service, cloud billing account, API credit purchase or payment has been enabled. All external integrations in RuntimeConfig remain disabled. No automatic CI workflow is enabled. Confirm free runner availability before enabling hosted CI.

## Remaining before a usable pilot

Run device/release checks; verify the building/gate catalogue; implement account isolation, authentication, provider acceptance, notifications, server-enforced quotes/approvals, disputes, and payment sandbox integration. Local SQLite records are not immutable audit evidence or access-controlled server records. They are not encrypted and are suitable for development data only.

The backend must enforce actor permissions, exact quote approval, atomic provider acceptance, payment idempotency and audit integrity. Client-side checks are not security boundaries. Do not enter real resident details until account isolation and secure storage are implemented.

## Repository status

The resident booking module was committed to the main branch on 25 November 2026. Source, tests, Android/iOS projects, generated database, dependency lockfile, .gitignore and Flutter version pin are available in this repository.

## Egyptian Arabic update — 28 November 2026

The preceding Android debug APK built successfully and was opened on the resident's emulator after scoped Pay/Workmanager Kotlin fixes and compiler memory limits. Those native fixes remain intact.

Arabic update validation: Flutter tests 13/13 passed, covering Arabic locale and RTL on an English-language test device, mobile-sized car requests, Gate 2, Arabic-input persistence, Arabic cancellation dialogs/events, validation errors, legacy-record labels, dates and plural forms. Dependency-free smoke checks remain 25/25. Static analysis reports no issues.

The Arabic update uses `GlobalMaterialLocalizations.delegates` from the existing `material_ui` package and forces `Locale('ar', 'EG')`, including on English-language devices. No new dependency or SDK version is needed, and pubspec files are unchanged. Resident-authored descriptions are preserved as entered. The database still stores stable service, gate, status and event identifiers; only their presentation changes.

For a local update, preserve any personal pubspec edits, pull with `git pull --no-rebase --ff-only`, run `flutter test`, and rebuild/install the debug APK with the same Flutter 3.50.0 SDK. Native testing of the translated APK remains pending until it is rebuilt on the resident's Mac. The app remains a local prototype with provider dispatch and payments disabled.
