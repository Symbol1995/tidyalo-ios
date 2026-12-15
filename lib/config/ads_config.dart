// =============================================================================
//  TIDYALO – AdMob configuration (THE one place for ad IDs)
// =============================================================================
//
//  Right now every iOS value below is one of Google's official iOS TEST IDs, so
//  the app shows test ads and is safe to run. Before submitting to the App Store:
//
//   1. AdMob › Apps › Add app › iOS › "Tidyalo" (bundle ID app.tidyalo.puzzle).
//   2. Create 3 ad units for it: Banner (anchored adaptive), Interstitial, Rewarded.
//   3. Paste the real values into the four `ios…` constants below:
//        iosAppId          <- App ID       (ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX)
//        iosBanner         <- Banner       (ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX)
//        iosInterstitial   <- Interstitial (ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX)
//        iosRewarded       <- Rewarded     (ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX)
//   4. ALSO paste the App ID into ios/Runner/Info.plist -> GADApplicationIdentifier
//      (the SDK reads the app ID from Info.plist; it must match iosAppId).
//
//  KEEP REAL IDS OUT OF GIT. Two ways:
//   a) GitHub Actions (recommended): leave the test IDs here and add the secrets
//      ADMOB_IOS_APP_ID / _BANNER_ID / _INTERSTITIAL_ID / _REWARDED_ID. The signed
//      job in .github/workflows/ios.yml patches this file + Info.plist at build time.
//   b) Local Xcode archive: paste them here + in Info.plist, build, then revert
//      (git checkout lib/config/ads_config.dart ios/Runner/Info.plist).
//
//  See docs/IOS_RELEASE.md, step "AdMob". Debug builds (flutter run) always use
//  the test IDs, even after you paste real ones, so you never click your own ads.
// =============================================================================

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class AdsConfig {
  AdsConfig._();

  // ---- iOS: REPLACE THESE FOUR WITH THE REAL TIDYALO iOS IDS FROM ADMOB ------
  static const iosAppId = 'ca-app-pub-3940256099942544~1458002511'; // TEST – also in Info.plist
  static const iosBanner = 'ca-app-pub-3940256099942544/2435281174'; // TEST adaptive banner
  static const iosInterstitial = 'ca-app-pub-3940256099942544/4411468910'; // TEST
  static const iosRewarded = 'ca-app-pub-3940256099942544/1712485313'; // TEST
  // ---------------------------------------------------------------------------

  // Google's official TEST IDs (never change these).
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2435281174';
  static const _testIosInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const _testIosRewarded = 'ca-app-pub-3940256099942544/1712485313';
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testAndroidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static const _testPublisher = 'ca-app-pub-3940256099942544';

  /// Android is a compile target for this repo. It always uses Google's test ids.
  static bool get _ios => !kIsWeb && Platform.isIOS;

  static String get banner => !_ios ? _testAndroidBanner : (kReleaseMode ? iosBanner : _testIosBanner);
  static String get interstitial => !_ios ? _testAndroidInterstitial : (kReleaseMode ? iosInterstitial : _testIosInterstitial);
  static String get rewarded => !_ios ? _testAndroidRewarded : (kReleaseMode ? iosRewarded : _testIosRewarded);

  /// True while any ad unit in use is a Google test ID (shown as a note in Settings).
  static bool get usesTestIds => [banner, interstitial, rewarded].any((id) => id.startsWith(_testPublisher));

  /// True if the iOS release IDs above have not been replaced yet.
  static bool get iosReleaseUsesTestIds =>
      [iosAppId, iosBanner, iosInterstitial, iosRewarded].any((id) => id.startsWith(_testPublisher));
}
