# Ohmly

Learn circuits by playing. Every level lights up your town.

Ohmly is a Flutter puzzle game that teaches practical house wiring to ITI, diploma and first-year engineering students in India. Each level is a true-scale room: tap a fitting, pick two screws, and press Walk · Test to check every switch combination.

## Layout

| Path | What |
| --- | --- |
| `packages/ohmly_domain` | Pure Dart circuit engine: model, circuit graph, simulator, lane router, solver. No Flutter. |
| `packages/ohmly_tools` | Level tools: checker, par solver, hint finder, the editor's review and the level generator, plus the `validate` / `solve` / `generate` CLI. |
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

## Make a level (dev builds)

`flutter run --flavor dev`, then **Level editor** on the room list. Start a
new level on scene art (or a plain grid), or open a bundled one, then:

1. **Fittings**: pick a kind and tap the scene to place it; drag to move.
2. **Lanes**: tap to add nodes, tap nodes in turn to run lanes between them
   (chained); select a lane to change its tracks or flip its side.
3. **Walk**: tap the door, then each point; pick "Flip s1" first to make a
   point a stop where the walker flips that switch.
4. **Cases**: add toggles (multi-way switching) and cases (switch positions
   and what each load must do).
5. **Level**: id, title, par, switch-on-neutral rule, scene, given wires.
6. **Check** runs the same checks as CI (including "the walk reaches every
   case") and the solver; **Use par** takes the solver's par and its wiring
   as the level's `solution`.
7. **Export** copies the level file. Save it as
   `app/assets/levels/<id>.json`, list it in `index.json`, and run
   `dart run ohmly_tools validate ../../app/assets/levels` in
   `packages/ohmly_tools`.

## Generating levels

Rooms built from SP switches, lamps and junction boxes can be drafted from
a chapter blueprint instead of by hand (chapter 2 is):
`dart run ohmly_tools generate blueprints/c02.json ../../app/assets/levels`
in `packages/ohmly_tools`. It picks spots, writes the cases, solves par,
lays lanes and runs the CI checks; a person writes the story in the
blueprint and reviews each room. See `packages/ohmly_tools/blueprints/README.md`.

## Hints

Hint places one correct wire and locks it (Undo and Start over leave it);
any hint wire costs that attempt the third ("no hints") bulb. Wires come
from the level file's `solution`, in its order, so list the phase run
first. The checker demands a solution of exactly par wires that passes and
lays out with no crossing; `solve` prints one to paste, and you may
reorder or hand-write it (the godown's follows the textbook tunnel order).
When the player wired another valid way, the solver finishes from their
wires within a check budget.

Tokens (offline, this device only): 3 free a day, topped up on the first
open of a new local day (unused ones do not pile up); every 3rd day in a
row with a passed Walk · Test adds 1 bonus token, kept up to 5. Numbers
live in `GameRules`.

Requires Flutter 3.50 (Dart 3.14). Android first: minSdk 24, targetSdk 36.
