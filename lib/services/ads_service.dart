import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/ads_config.dart';
import '../core/ad_logic.dart';

void _log(String msg) {
  if (kDebugMode) debugPrint('TidyaloAds: $msg');
}

/// Consent (UMP) → App Tracking Transparency → Mobile Ads init → ad loading.
///
/// Banners only on menus. Interstitials only after a finished level (every 3rd,
/// at least 20 seconds apart). Rewarded ads only when the player asks for a
/// hint or extra holding slots.
class AdsService extends ChangeNotifier {
  AdsService._();
  static final AdsService instance = AdsService._();

  bool canRequestAds = false;

  /// canRequestAds, or the consent flow failed. Use this to decide about ad UI.
  bool mayRequestAds = false;
  bool sdkReady = false;
  bool privacyOptionsRequired = false;

  /// Tidyalo Pro. Removes ads and unlocks unlimited hints.
  bool isPro = false;

  /// Debug / screenshot switch.
  bool forceHidden = false;

  bool get showAds => AdGate.showAds(isPro: isPro, forceHidden: forceHidden, mayRequestAds: mayRequestAds, sdkReady: sdkReady);

  bool _attached = false;
  bool _initStarted = false;
  bool _consentRequested = false;
  SharedPreferences? _prefs;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;
  bool rewardedReady = false;

  static bool get _supported => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  AdPacing get _pacing => AdPacing(
    completedSinceLastAd: _prefs?.getInt('ads_levels') ?? 0,
    lastShownAtMs: _prefs?.getInt('ads_last_shown') ?? const AdPacing().lastShownAtMs,
  );

  set _pacing(AdPacing pacing) {
    _prefs?.setInt('ads_levels', pacing.completedSinceLastAd);
    _prefs?.setInt('ads_last_shown', pacing.lastShownAtMs);
  }

  /// Call once at startup. Restores the cached Pro flag and a previous consent result.
  Future<void> attach() async {
    if (_attached) return;
    _attached = true;
    _prefs = await SharedPreferences.getInstance();
    isPro = _prefs!.getBool('pro') ?? false;
    notifyListeners();
    if (!_supported) return;
    try {
      if (await ConsentInformation.instance.canRequestAds()) {
        await _onConsentResult(true, false, 'cached');
      }
    } catch (e) {
      _log('attach: $e');
    }
  }

  /// Shows the consent form when required (EEA/UK/CH), then the iOS tracking prompt.
  /// Only after the first-launch language screen.
  void gatherConsent() {
    if (!_supported || _consentRequested) return;
    _consentRequested = true;
    final params = ConsentRequestParameters(
      tagForUnderAgeOfConsent: false,
      consentDebugSettings: kDebugMode ? ConsentDebugSettings(debugGeography: DebugGeography.debugGeographyEea) : null,
    );
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        _log('consent: info updated');
        await ConsentForm.loadAndShowConsentFormIfRequired((FormError? err) async {
          if (err != null) _log('consent form error ${err.errorCode}: ${err.message}');
          await _onConsentResult(await ConsentInformation.instance.canRequestAds(), err != null, 'form');
        });
      },
      (FormError err) async {
        _log('consent info update failed ${err.errorCode}: ${err.message}');
        await _onConsentResult(await ConsentInformation.instance.canRequestAds(), true, 'update');
      },
    );
  }

  Future<void> _onConsentResult(bool canRequest, bool error, String source) async {
    canRequestAds = canRequest;
    mayRequestAds = mayRequestAds || AdGate.shouldInitSdk(canRequestAds: canRequest, consentError: error);
    try {
      privacyOptionsRequired =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
    } catch (_) {}
    _log('consent result ($source): canRequestAds=$canRequest error=$error -> mayRequestAds=$mayRequestAds');
    notifyListeners();
    if (mayRequestAds && source != 'cached') await _requestTracking();
    if (mayRequestAds) await _initSdk();
  }

  /// App Tracking Transparency (iOS 14.5+), after the consent form and before ads load.
  /// If the player declines, AdMob serves non-personalised ads.
  Future<void> _requestTracking() async {
    if (!Platform.isIOS) return;
    try {
      if (await AppTrackingTransparency.trackingAuthorizationStatus == TrackingStatus.notDetermined) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        final status = await AppTrackingTransparency.requestTrackingAuthorization();
        _log('ATT: $status');
      }
    } catch (e) {
      _log('ATT failed: $e');
    }
  }

  Future<void> _initSdk() async {
    if (_initStarted) return;
    _initStarted = true;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg, ageRestrictedTreatment: AgeRestrictedTreatment.unspecified),
    );
    await MobileAds.instance.initialize();
    sdkReady = true;
    _log('MobileAds ready (showAds=$showAds, testIds=${AdsConfig.usesTestIds})');
    notifyListeners();
    _preload();
  }

  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((FormError? err) async {
      if (err != null) _log('privacy options: ${err.message}');
      await _onConsentResult(await ConsentInformation.instance.canRequestAds(), err != null, 'privacyOptions');
    });
  }

  void updatePro(bool pro) {
    isPro = pro;
    _prefs?.setBool('pro', pro);
    if (pro) {
      _interstitial?.dispose();
      _interstitial = null;
    }
    notifyListeners();
  }

  static AdRequest request() => const AdRequest();

  void _preload() {
    _loadInterstitial();
    _loadRewarded();
  }

  void _loadInterstitial() {
    if (!showAds || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdsConfig.interstitial,
      request: request(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loadingInterstitial = false;
          _log('interstitial loaded');
        },
        onAdFailedToLoad: (e) {
          _interstitial = null;
          _loadingInterstitial = false;
          _log('interstitial failed ${e.code}: ${e.message}');
        },
      ),
    );
  }

  void _loadRewarded() {
    if (isPro || !mayRequestAds || !sdkReady || _rewarded != null || _loadingRewarded) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdsConfig.rewarded,
      request: request(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _loadingRewarded = false;
          rewardedReady = true;
          notifyListeners();
          _log('rewarded loaded');
        },
        onAdFailedToLoad: (e) {
          _rewarded = null;
          _loadingRewarded = false;
          rewardedReady = false;
          _log('rewarded failed ${e.code}: ${e.message}');
        },
      ),
    );
  }

  /// After a level is finished (win overlay, never mid-level). Shows an interstitial
  /// only when pacing allows, then runs [then] so navigation waits for the ad.
  void afterLevel(VoidCallback then) {
    if (!_attached || _prefs == null) {
      then();
      return;
    }
    var pacing = _pacing.onLevelFinished();
    final ad = _interstitial;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!showAds || ad == null || !pacing.shouldShow(now)) {
      _pacing = pacing;
      _loadInterstitial();
      then();
      return;
    }
    _pacing = pacing.onShown(now);
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        then();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        then();
        _loadInterstitial();
      },
    );
    ad.show();
  }

  /// Opt-in rewarded ad. [onReward] runs only if the player earned the reward.
  void showRewarded({required VoidCallback onReward, required VoidCallback onUnavailable}) {
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      onUnavailable();
      return;
    }
    _rewarded = null;
    rewardedReady = false;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (earned) onReward();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        onUnavailable();
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (_, _) => earned = true);
  }
}
