/// App-wide constants for the iOS build of Tidyalo.
class AppConfig {
  AppConfig._();

  /// Reverse-DNS id. Kinova ships as `app.kinova.fitness`; Arrolo as
  /// `app.arrolo.puzzle`. Tidyalo keeps that shape.
  static const bundleId = 'app.tidyalo.puzzle';

  /// Non-consumable created in App Store Connect. Removes ads and unlocks unlimited hints.
  static const proProductId = 'tidyalo_remove_ads_pro';

  /// Hosted privacy policy. The in-app page is the offline copy of the same text.
  static const privacyPolicyUrl = 'https://symbol1995.github.io/meme-creator-privacy-policy/tidyalo/';

  /// Shown in Settings › About. Keep in sync with `version:` in pubspec.yaml.
  static const versionName = '1.0.0';
}
