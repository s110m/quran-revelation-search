# Cross-platform release guide

The application code is complete for Android, iOS/iPadOS, macOS, Windows, and web. The web/PWA route is the fastest way to make the app available to everyone; native store packages require publisher-owned credentials.

## Installable web app

The `flutter-pages.yml` workflow deploys the app to:

<https://s110m.github.io/quran-revelation-search/>

After the first successful load, the generated service worker caches the application for offline use.

- iPhone/iPad: open the URL in Safari, tap Share, then **Add to Home Screen**.
- Android: open the URL in Chrome, then choose **Install app** or **Add to Home screen**.
- macOS: Safari offers **Add to Dock**; Chromium browsers offer **Install** from the address bar/menu.
- Windows: Edge and Chrome offer **Install app** from the address bar/menu.

GitHub Pages must use **GitHub Actions** as its deployment source in the repository's Pages settings.

## GitHub build artifacts

Run the **Cross-platform release builds** workflow manually for test artifacts. Pushing a tag such as `v2.0.0` runs all platform builds and creates a GitHub Release.

```shell
git tag v2.0.0
git push origin v2.0.0
```

The workflow produces Android APK/AAB, Windows ZIP, macOS ZIP, iOS validation output, and a web ZIP. Unsigned Apple artifacts validate the source but are not substitutes for App Store-signed packages.

## Android and Google Play

Local builds fall back to Flutter's debug signing key so APK testing remains possible. Before a public Android release, create and securely retain a dedicated upload keystore. Never commit it.

For GitHub Actions, configure these repository secrets:

- `ANDROID_KEYSTORE_BASE64`: Base64-encoded upload keystore
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

The release workflow then creates `android/key.properties` only on the runner and signs the APK/AAB with the private upload key. Upload the AAB to Google Play; keep Play App Signing enabled.

## iPhone/iPad and App Store

Apple requires macOS, Xcode, an App Store Connect application, and an Apple Developer Program membership for public distribution.

1. On a Mac, install the same Flutter stable version and run `flutter doctor -v`.
2. Open `quran_app/ios/Runner.xcworkspace` in Xcode.
3. Select the owner's Apple Developer team under **Signing & Capabilities**.
4. Confirm the bundle ID `org.quransessions.quransearch` in App Store Connect.
5. Test on physical iPhone/iPad devices and through TestFlight.
6. Build/archive in Xcode or run `flutter build ipa --release`, then upload through Xcode/Transporter.

The repository cannot contain the distribution certificate or provisioning profile; those belong to the publisher account.

## macOS distribution

Build on a Mac with `flutter build macos --release`. For normal distribution outside the Mac App Store, sign with a Developer ID Application certificate and notarize the ZIP/DMG. For the Mac App Store, configure the corresponding App Store provisioning profile in Xcode.

An unsigned CI ZIP is useful for verification but will trigger Gatekeeper warnings and is not the final public package.

## Windows

Run `flutter build windows --release`, then distribute the full `build/windows/x64/runner/Release` directory as a ZIP. Code-signing the executable removes most SmartScreen friction but requires a publisher certificate.

## Release checklist

1. Update `version` in `quran_app/pubspec.yaml`.
2. Regenerate offline data with `python tools/export_flutter_data.py`.
3. Run Python and Flutter tests.
4. Review the source and Quran-data publication rights.
5. Test phone, tablet, and desktop layouts.
6. Confirm Android and Apple signing identities.
7. Push the release tag and inspect every CI artifact before store submission.
