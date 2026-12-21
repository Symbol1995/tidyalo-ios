# Tidyalo

Tidy Room Sort Puzzle for iPhone. Each level is a cozy messy room. Tap an item nothing is covering and it flies into the matching basket, or waits in a small tray. Fill a basket and the next group appears. Clear the room.

Offline. No account. English, German, and Arabic.

## Play

One hundred and ten levels, plus a daily room. Early rooms already hold twenty-odd things; later rooms pile up toward sixty. Every level is generated so a recorded order clears the room, and a separate solver has to find a win as well. The tests play both back. Difficulty steps up by how many things are in the piles and how tight the tray is.

Stars, undo, shuffle, and hints. A few hints are free, and a rewarded ad can earn another or add two tray slots after the tray fills. **Tidyalo Pro** (`tidyalo_remove_ads_pro`) removes ads and includes unlimited hints.

Banners only on the home screen, the level map, and settings. An interstitial, when pacing allows, runs after a level is finished (after each clear, and not twice in twenty seconds). Never mid-level. Remove ads (Tidyalo Pro) is in Settings from the first launch, and the hint button is on every level.

## Build

Flutter 3.50, Dart 3.14. iOS plugins use Swift Package Manager. iPhone only (`TARGETED_DEVICE_FAMILY = 1`, no iPad orientation keys).

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

`flutter test` includes a solvability check for every campaign level and thirty daily rooms.

Ad units in git are Google's official test ids. See `lib/config/ads_config.dart` and `docs/IOS_RELEASE.md`.

Bundle id: `app.tidyalo.puzzle`.

## CI

`.github/workflows/ios.yml`

- Every push and pull request: analyze, test, privacy-manifest check, and an unsigned debug iOS build (`flutter build ios --debug --no-codesign`). No secrets.
- Manual run: signed App Store IPA and optional TestFlight upload. That job needs the signing and AdMob secrets listed in `docs/IOS_RELEASE.md`. They are not in this repo yet. The names match the Arrolo and Kinova iOS workflows.

`ios/Runner/PrivacyInfo.xcprivacy` sets `NSPrivacyTracking` to false and does not include `NSPrivacyTrackingDomains`. Tracking set to true with an empty domain list was rejected as ITMS-91064.

## Store

Listing copy in English, German, and Arabic: `docs/APP_STORE_TEXTS.md`.

Screenshots, rendered from the UI and flattened to RGB (no alpha):

- 6.7-inch, 1290 × 2796: `docs/store/screenshots/iphone_6_7/`
- 6.5-inch, 1284 × 2778: `docs/store/screenshots/iphone_6_5/`

Home, a level in progress, the level map, the clear screen, and the same level in the dark theme.

App icon: `assets/brand/icon.png` (1024, no alpha) and the iOS icon set.

`tool/shots/capture_test.dart` re-renders those screenshots (`flutter test tool/shots/capture_test.dart`).

Nunito, Cairo, and Roboto are included under the SIL Open Font License. See `assets/fonts/OFL-*.txt`.
