# Ohmly: rules for working in this repo

This is a real product, not a demo. Code must be clean, SOLID and testable. Source of truth for the game: the design doc and implementation plan in the project.

## Layout
- `packages/ohmly_domain`: pure Dart circuit engine. No Flutter, no I/O, no clocks, no `dart:math Random` (use the seeded RNG). Same input, same output.
- `packages/ohmly_tools`: level tools (checker, solver, the editor's `LevelReviewer`) on top of the domain package; pure Dart in `lib/` (the dev-only level editor uses it), CLI in `bin/`.
- `app/brand/`: app icon and splash source SVGs, written by `app/tool/app_icon_art.dart`; `flutter test tool/app_icon_render.dart` (in `app/`) draws every Android/iOS icon and splash PNG from them.
- `app/lib/core/`: shared only: config, constants, content (`LevelAssets`, the bundled level files), db (Drift `AppDatabase`; run `dart run build_runner build` in `app/` after changing tables, commit the `.g.dart`), di, error, id, router, theme, time (`Clock`, never `DateTime.now()` in features).
- `app/lib/features/<name>/` always has:
  - `data/` → `datasources/` (raw reads, may throw `AppException`), `models/` (JSON + `toEntity()`), `repositories/` (`*Impl`, wraps every call in `guard()`)
  - `domain/` → `entities/`, `repositories/` (abstract interfaces), `usecases/` (one public `call()` each)
  - `presentation/bloc/`, `presentation/screen/`, `presentation/widgets/`
  - `<name>_injection.dart` → `registerXFeature(GetIt)`; `core/di/injector.dart` only calls these.

## Electrical rules follow standards
Every rule the game checks, teaches or draws (safety checks, colours, switching) must trace to a wiring standard: IS 732 first, then IEC 60364 / BS 7671. Record it in `docs/wiring-standards.md` (source, clause, status) and cite it in a comment on the rule. No source = ask Dev, do not invent a rule.

## SOLID, concretely
- **S**: a bloc maps events to use cases and results to states; rules live in use cases or `ohmly_domain`. A screen creates the bloc; a view widget only renders it.
- **O**: new behaviour = a new class behind an existing interface (a new data source, a new reporter), registered in DI. Do not edit callers to add a case.
- **L**: fakes and real implementations honour the same contract (never throw where the interface returns `Result`).
- **I**: small interfaces per need (`RoomDataSource`, `RoomRepository`, `ErrorReporter`), not one big service.
- **D**: depend on abstractions passed through constructors. No static mutable singletons. `getIt` is used only in `*_injection.dart`, `bootstrap.dart` and screen widgets that create blocs.

## Errors
- No try/catch in blocs, use cases or widgets.
- Data sources throw `AppException` subclasses; repositories return `Result<T>` via `guard(..., reporter:)`; blocs `when(ok:, err:)` into states holding a `Failure`.
- Unexpected errors reach `ErrorReporter` through `guard`, `AppBlocObserver`, `FlutterError.onError` or `PlatformDispatcher.onError`.
- Screens show `failure.messageKey` through l10n, never `detail`.

## Constants
No magic numbers or strings in features: `core/constants/` (GameRules, AppDurations, AppSizes, AssetPaths) and `core/router/routes.dart`. Colours from `OhmlyColors`.

## Flavors
One `lib/main.dart`. `flutter run --flavor dev`, `flutter build appbundle --flavor prod`. Dev-only code goes behind `Flavor.isDev` (compile-time, tree-shaken from prod).

## Tests (required with every change)
- Domain: `cd packages/ohmly_domain && dart test`
- App: `cd app && flutter test`. Mirror `lib/` under `test/`; shared fakes in `test/helpers/`. Use cases and repositories get unit tests, blocs get `bloc_test`, view widgets get widget tests with `MockBloc`.
- Before committing: `dart format .`, `dart analyze --fatal-infos packages`, `flutter analyze --fatal-infos` in `app/`.

## Handing work to Dev
Until the GitHub repo is reachable, every iteration ends with a NEW tar.gz plus a `ohmly-v<old>-to-v<new>.patch` of the new commits (Dev applies it with git am or git apply to see diffs) in the project's `code/` folder, named `ohmly-v<commit count>-<topic>.tar.gz` (for example `ohmly-v8-simulator.tar.gz`), with git history, no `.dart_tool`/`build`. Never reuse a name. Update `code/commit-messages.md` too.
