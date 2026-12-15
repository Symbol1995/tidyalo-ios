import 'package:flutter/widgets.dart';

import '../core/game.dart';
import '../services/feedback.dart';
import 'progress.dart';

class AppState extends ChangeNotifier {
  AppState({required this.store, Progress? initial}) : progress = initial ?? const Progress();

  final ProgressStore store;
  Progress progress;

  Future<void> load() async {
    final saved = await store.load();
    if (saved != null) progress = saved;
    _applyFeel();
    notifyListeners();
  }

  String get languageCode {
    final code = progress.language;
    if (code == 'de' || code == 'ar' || code == 'en') return code;
    return 'en';
  }

  void _applyFeel() {
    AudioService.instance.enabled = progress.sound;
    Haptics.enabled = progress.haptics;
  }

  void _update(Progress next) {
    progress = next;
    _applyFeel();
    notifyListeners();
    store.save(progress);
  }

  void chooseLanguage(String code) => _update(progress.copyWith(languageChosen: true, language: code));

  void setTheme(String theme) => _update(progress.copyWith(theme: theme));

  void setSound(bool value) => _update(progress.copyWith(sound: value));

  void setHaptics(bool value) => _update(progress.copyWith(haptics: value));

  void markHowTo() {
    if (progress.howToSeen) return;
    _update(progress.copyWith(howToSeen: true));
  }

  void completeLevel(int id, int stars) {
    final nextStars = Map<int, int>.from(progress.stars);
    nextStars[id] = stars > (nextStars[id] ?? 0) ? stars : nextStars[id]!;
    var unlocked = progress.unlocked;
    if (id == unlocked && id < levelCount) unlocked = id + 1;
    _update(progress.copyWith(stars: nextStars, unlocked: unlocked));
  }

  void completeDaily(String key, int stars) {
    final best = progress.dailyDay == key ? (stars > progress.dailyStars ? stars : progress.dailyStars) : stars;
    _update(progress.copyWith(dailyDay: key, dailyStars: best));
  }

  bool spendHint() {
    if (progress.freeHints <= 0) return false;
    _update(progress.copyWith(freeHints: progress.freeHints - 1));
    return true;
  }

  void grantHint() => _update(progress.copyWith(freeHints: progress.freeHints + 1));
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.state, required super.child});

  final AppState state;

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.state;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => oldWidget.state != state;
}
