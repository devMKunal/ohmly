# Ohmly

Learn circuits by playing. Every level lights up your town.

Ohmly is a Flutter puzzle game that teaches practical house wiring to ITI, diploma and first-year engineering students in India. Each level is a true-scale room: tap a fitting, pick two screws, and press Walk · Test to check every switch combination.

## Layout

| Path | What |
| --- | --- |
| `packages/ohmly_domain` | Pure Dart circuit engine: model, circuit graph, simulator, lane router, solver. No Flutter. |
| `packages/ohmly_tools` | CLI for levels: validator, solver, daily puzzle check (coming in weeks 2 to 4). |
| `app/` | The Flutter app. Every feature uses `data/`, `domain/`, `presentation/{bloc,screen,widgets}`; shared code lives in `core/`. |

## Run the engine tests

```sh
flutter pub get          # the workspace includes the app, so use flutter
cd packages/ohmly_domain && dart test
```

## Run the app

```sh
cd app
flutter run --flavor dev                    # Ohmly Dev, package id suffix .dev
flutter build appbundle --flavor prod       # what ships on Play
flutter test
```

Requires Flutter 3.50 (Dart 3.14). Android first: minSdk 24, targetSdk 36.
