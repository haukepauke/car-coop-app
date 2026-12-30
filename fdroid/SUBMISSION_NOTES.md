# Car Coop on F-Droid

[Published app](https://f-droid.org/packages/net.carcoop.app/) · [F-Droid build metadata](https://gitlab.com/fdroid/fdroiddata/-/blob/master/metadata/net.carcoop.app.yml)

## Release 1.0.7

The release tag is `1.0.7`. The app uses `1.0.7+8` in `pubspec.yaml`.
Gradle and F-Droid multiply the build number by 10 and add an architecture suffix.

| ABI | Flutter target | Version code |
| --- | --- | --- |
| armeabi-v7a | android-arm | 81 |
| arm64-v8a | android-arm64 | 82 |
| x86_64 | android-x64 | 83 |

Use Flutter 3.41.6 from `.flutter-version` and Android NDK `28.2.13676358` for all three builds. The JNI dependency requires this newer NDK. Leave the existing 1.0.5 and 1.0.6 build entries unchanged.

## Local verification

Run from the root of the app repository.

```sh
flutter pub get --enforce-lockfile
dart run build_runner build
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --split-per-abi
```

The unsigned APKs are in `build/app/outputs/flutter-apk/`. F-Droid builds and signs its own copies.

## Publication

1. Check the release commit includes the version bump, lockfile, Flutter pin and English release notes in `fastlane/metadata/android/en-US/changelogs/default.txt`.
2. Push the release commit and its numeric tag to the app repository. F-Droid watches tags with three numeric components and no prefix.
3. Check upstream `fdroiddata` for automatically generated entries before submitting a merge request. If the entries already exist, update them in place. Otherwise add the three new builds from [the local recipe](metadata/net.carcoop.app.yml). Use the tagged commit hash in the submitted recipe. Preserve any intervening changes in upstream metadata.
4. Verify the new builds use NDK `28.2.13676358`, check the [build logs](https://f-droid.org/wiki/page/net.carcoop.app/lastbuild), and confirm the published version codes.
