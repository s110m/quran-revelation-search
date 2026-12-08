# Quran Search — cross-platform app

Flutter client for the offline Persian Quran search application. One codebase targets Android, iOS/iPadOS, macOS, Windows, and the installable web app.

## Features

- Fully offline corpus with 6,236 verses
- Persian right-to-left responsive interface
- OR, AND, and exact-phrase search modes
- Arabic/Persian character normalization and diacritic-insensitive search
- Full verse text and approximate revelation metadata
- Responsive result cards for phones, tablets, and desktops
- CSV-compatible result copying for Excel or another spreadsheet

## Development

Flutter 3.50.2 or newer is recommended.

```shell
flutter pub get
flutter analyze
flutter test
flutter run
```

Common release builds:

```shell
flutter build apk --release --split-per-abi
flutter build appbundle --release
flutter build ios --release
flutter build macos --release
flutter build windows --release
flutter build web --release
```

iOS and macOS builds require macOS and Xcode. Android builds require the Android SDK. Store releases also require the owner's signing credentials.

## Offline data

`assets/data/quran_data.json` is generated from the repository's existing Python corpus and revelation tables. Do not edit the JSON by hand. From the repository root, run:

```shell
python tools/export_flutter_data.py
```

CI regenerates this asset and fails if the checked-in copy is stale.

## Platform identity

- Bundle/application ID: `org.quransessions.quransearch`
- Display name: `Quran Search`
- Version source: `pubspec.yaml`

See [`../docs/RELEASING.md`](../docs/RELEASING.md) for signing, store publication, and GitHub release instructions.
