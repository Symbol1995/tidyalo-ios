import 'package:flutter_test/flutter_test.dart';
import 'package:tidyalo/core/ad_logic.dart';
import 'package:tidyalo/l10n/strings.dart';
import 'package:tidyalo/state/app_state.dart';
import 'package:tidyalo/state/progress.dart';

void main() {
  test('progress round-trips and keeps the best stars', () {
    final store = MemoryProgressStore();
    final state = AppState(store: store, initial: const Progress(languageChosen: true, language: 'de'));
    state.completeLevel(1, 2);
    state.completeLevel(1, 3);
    state.completeLevel(1, 1);
    expect(state.progress.starsFor(1), 3);
    expect(state.progress.unlocked, 2);
    state.completeDaily('2026-12-15', 2);
    state.completeDaily('2026-12-15', 1);
    expect(state.progress.dailyStars, 2);
    final again = Progress.fromJson(state.progress.toJson());
    expect(again.starsFor(1), 3);
    expect(again.unlocked, 2);
    expect(again.language, 'de');
    expect(again.dailyDay, '2026-12-15');
    expect(store.saved?.starsFor(1), 3);
  });

  test('hints spend and restore', () {
    final state = AppState(store: MemoryProgressStore(), initial: const Progress(freeHints: 1));
    expect(state.spendHint(), isTrue);
    expect(state.progress.freeHints, 0);
    expect(state.spendHint(), isFalse);
    state.grantHint();
    expect(state.progress.freeHints, 1);
  });

  test('interstitials wait for every third clear and a quiet gap', () {
    var pacing = const AdPacing();
    pacing = pacing.onLevelFinished();
    pacing = pacing.onLevelFinished();
    expect(pacing.shouldShow(0), isFalse);
    pacing = pacing.onLevelFinished();
    expect(pacing.shouldShow(0), isTrue);
    pacing = pacing.onShown(1000);
    expect(pacing.shouldShow(1000 + 19999), isFalse);
    pacing = pacing.onLevelFinished().onLevelFinished().onLevelFinished();
    expect(pacing.shouldShow(1000 + 20000), isTrue);
  });

  test('ads stay hidden for pro and before consent', () {
    expect(AdGate.shouldInitSdk(canRequestAds: true, consentError: false), isTrue);
    expect(AdGate.shouldInitSdk(canRequestAds: false, consentError: true), isTrue);
    expect(AdGate.shouldInitSdk(canRequestAds: false, consentError: false), isFalse);
    expect(
      AdGate.showAds(isPro: true, forceHidden: false, mayRequestAds: true, sdkReady: true),
      isFalse,
    );
    expect(
      AdGate.showAds(isPro: false, forceHidden: false, mayRequestAds: true, sdkReady: true),
      isTrue,
    );
  });

  test('English, German, and Arabic expose the same phrases', () {
    expect(S.keysFor('de'), S.keysFor('en'));
    expect(S.keysFor('ar'), S.keysFor('en'));
    expect(S('ar').rtl, isTrue);
    expect(S('de').kindName('book'), 'Buch');
    expect(S('ar').roomName('kitchen'), 'المطبخ');
  });

  test('broken progress falls back instead of throwing', () {
    expect(Progress.fromJson({'unlocked': 9999, 'freeHints': -4, 'stars': {'nope': 1, '3': 4}}).unlocked, 110);
    expect(Progress.fromJson({'unlocked': 9999}).freeHints, 3);
  });
}
