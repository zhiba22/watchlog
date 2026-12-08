# WatchLog

A student who watches several TV series at once keeps one list of what they plan to
watch, are watching and have finished, with progress and a rating for each, and finds
new shows through search. (Catalogue: TVMaze. Your list: MockAPI.io.)

## First setup

This folder holds `lib/`, `test/`, `tool/`, `env/` and `pubspec.yaml`. The platform
folders (`android/`, `ios/`) come from Flutter:

```bash
flutter create --org kz.kbtu --project-name watchlog --platforms=android,ios .
git status        # if flutter create changed lib/main.dart or test/, restore ours
rm -f test/widget_test.dart
flutter pub get
```

## Run

```bash
flutter run --dart-define=USE_FAKES=true            # no network (the defence)
flutter run --dart-define-from-file=env/prod.json   # real APIs
```

Fake login: `demo` / `demo1234`.

## Check

```bash
flutter analyze
dart format .
bash tool/check_layers.sh      # prints nothing when the layers are respected
flutter test
```

## Architecture

- `lib/core/` — `api/` (ApiClient, sealed ApiException, Json readers), `storage/`
  (SecureStore), `env.dart` (the only `fromEnvironment`), `state/`.
- `lib/features/<name>/` — `models/`, `data/` (interface, Http..., Fake...), `state/`.
- `lib/main.dart` — the composition root; the only file that names Http... classes.
