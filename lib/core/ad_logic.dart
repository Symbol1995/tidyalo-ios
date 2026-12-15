/// Interstitial frequency cap. Interstitials are only considered after a level
/// is finished (never during one). Shown at most every [everyNth] cleared
/// levels and at least [minIntervalMs] apart.
class AdPacing {
  const AdPacing({
    this.completedSinceLastAd = 0,
    this.lastShownAtMs = -4611686018427387904,
    this.everyNth = 3,
    this.minIntervalMs = 20000,
  });

  final int completedSinceLastAd;
  final int lastShownAtMs;
  final int everyNth;
  final int minIntervalMs;

  AdPacing onLevelFinished() => AdPacing(
    completedSinceLastAd: completedSinceLastAd + 1,
    lastShownAtMs: lastShownAtMs,
    everyNth: everyNth,
    minIntervalMs: minIntervalMs,
  );

  bool shouldShow(int nowMs) => completedSinceLastAd >= everyNth && nowMs - lastShownAtMs >= minIntervalMs;

  AdPacing onShown(int nowMs) =>
      AdPacing(completedSinceLastAd: 0, lastShownAtMs: nowMs, everyNth: everyNth, minIntervalMs: minIntervalMs);
}

/// When may Tidyalo initialise the Mobile Ads SDK and request ads?
///
/// - UMP says canRequestAds (consent given or not required, or a cached result) → yes.
/// - The UMP request or the form failed (network, or the Google test app id in the EEA)
///   → still proceed; Google then serves limited ads.
/// - Consent is still being gathered, or the first-launch language screen is up → not yet.
class AdGate {
  AdGate._();

  static bool shouldInitSdk({required bool canRequestAds, required bool consentError}) => canRequestAds || consentError;

  /// Banner and interstitial visibility. Never for Pro, and only after the SDK is ready.
  static bool showAds({required bool isPro, required bool forceHidden, required bool mayRequestAds, required bool sdkReady}) =>
      !isPro && !forceHidden && mayRequestAds && sdkReady;
}
