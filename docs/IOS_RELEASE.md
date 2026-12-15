# Tidyalo iOS release

Bundle ID: `app.tidyalo.puzzle` (Kinova ships as `app.kinova.fitness`, Arrolo as `app.arrolo.puzzle`; same `app.<name>.<product>` shape).

Product id for the non-consumable: `tidyalo_remove_ads_pro`.

The project is a Flutter 3.50 app. iOS plugins are linked with Swift Package Manager, which is what `flutter create` generates on this SDK. There is no Podfile.

The app is iPhone only: `TARGETED_DEVICE_FAMILY = 1`, portrait only, and `Info.plist` has no `UISupportedInterfaceOrientations~ipad` key. That is the same shape Arrolo used to avoid Apple error 90474.

## What is already in git

- Google's official **test** ad unit ids in `lib/config/ads_config.dart` and `GADApplicationIdentifier` in `ios/Runner/Info.plist`.
- `ios/Runner/PrivacyInfo.xcprivacy` with `NSPrivacyTracking` false and **no** `NSPrivacyTrackingDomains` key. Tracking set to true with an empty domain list was rejected as ITMS-91064.
- CI checks that manifest on every pull request, and again inside the built app and the signed IPA.

Debug builds keep using the test ids even after real ones are pasted, so a local `flutter run` cannot spend a real impression.

## Secrets the release job needs

These are **not** in the repo. Add them under Settings → Secrets and variables → Actions. Names match the Arrolo and Kinova workflows. None of the secret names contain the app name, so they stay exactly as listed (there is nothing to rename from `arrolo` to `tidyalo`).

Signing and ads (the release job stops if any of these are missing):

| Secret | What it is |
| --- | --- |
| `IOS_DIST_CERT_P12_BASE64` | Apple Distribution certificate, `.p12`, base64 |
| `IOS_DIST_CERT_PASSWORD` | Password for that `.p12` |
| `IOS_PROVISION_PROFILE_BASE64` | App Store profile for `app.tidyalo.puzzle`, base64 |
| `IOS_TEAM_ID` | Apple Team ID |
| `KEYCHAIN_PASSWORD` | Temporary keychain password for the runner |
| `ADMOB_IOS_APP_ID` | AdMob iOS app id (`ca-app-pub-…~…`) |
| `ADMOB_IOS_BANNER_ID` | Anchored adaptive banner unit |
| `ADMOB_IOS_INTERSTITIAL_ID` | Interstitial unit |
| `ADMOB_IOS_REWARDED_ID` | Rewarded unit |

TestFlight upload (only if "Upload to TestFlight" is left on):

| Secret | What it is |
| --- | --- |
| `ASC_KEY_ID` | App Store Connect API key id |
| `ASC_ISSUER_ID` | App Store Connect issuer id |
| `ASC_API_KEY_P8_BASE64` | The `.p8` key, base64 |

The unsigned job (`flutter build ios --debug --no-codesign`) does not read any of these.

## Before the first signed upload

1. App Store Connect: new app, bundle id `app.tidyalo.puzzle`, name **Tidyalo: Tidy Room Sort Puzzle**.
2. In-App Purchase: non-consumable `tidyalo_remove_ads_pro`.
3. AdMob: iOS app for that bundle id, then a banner, an interstitial, and a rewarded unit. Put the four ids in the secrets above. The release job writes them into `ads_config.dart` and `Info.plist` on the runner and does not commit them.
4. Privacy policy URL for the store listing: `https://symbol1995.github.io/meme-creator-privacy-policy/tidyalo/`. The same text is in the app, offline, under Settings → Privacy policy.
5. Listing copy: `docs/APP_STORE_TEXTS.md`. Screenshots: `docs/store/screenshots/`.

## Run the workflow

Pushing to `main` or opening a pull request runs analyze, tests, the privacy check, and an unsigned debug iOS build.

A signed IPA is manual: Actions → iOS → Run workflow. That job needs the secrets above. Leave "Upload to TestFlight" on only after the app record exists.
