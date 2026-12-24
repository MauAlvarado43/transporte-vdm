# Transporte · Valle de México

Offline Android app with a public transit map of the Valley of Mexico (Metro, Metrobús, Mexibús,
Tren Ligero, Cablebús, Trolebús and Tren Suburbano) and a trip planner that runs on the phone.
The UI is in Spanish (Mexico).

## Commands

```sh
bin/setup.sh          # dependencies
bin/run.sh            # run on the connected phone or emulator
bin/build.sh          # APK + app bundle in dist/, version bumped
bin/build.sh apk      # APK only
bin/release.sh        # bump the version and push; GitHub publishes the release
```

Every new version pushed to `main` becomes a [GitHub release](../../releases) with the APK.

On Windows, use the `.bat` files with the same names. Versioning and signing are described in
[CLAUDE.md](CLAUDE.md).

## Data

`assets/data/` is generated from the original HTML map:

```sh
bin/data.sh ~/Downloads/Transporte-Valle-de-Mexico.html
```

- `lines.json`: lines, trips, stations, colors and codes.
- `base.bin`: streets, parks, water and borders (32-bit integers).
- `labels.json`: street, park, neighborhood and municipality names.

## Layout

| Folder | Contents |
| ------ | -------- |
| `lib/app/` | App shell: loading screen and system bars. |
| `lib/core/` | Small helpers: text normalization, formatting, coordinates. |
| `lib/data/` | Transit network and base map models and loaders. |
| `lib/routing/` | Offline trip planner. |
| `lib/state/` | App state and actions, split by feature. |
| `lib/map/` | Camera, gestures and the map renderer (one file per layer). |
| `lib/ui/` | Screens, bottom sheet pages and shared widgets. |
