import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidyalo/main.dart';
import 'package:tidyalo/state/app_state.dart';
import 'package:tidyalo/state/progress.dart';
import 'package:tidyalo/ui/home_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> pumpFresh(WidgetTester tester) async {
    final state = AppState(store: MemoryProgressStore());
    await tester.pumpWidget(TidyaloApp(state: state));
    await tester.pump();
    return state;
  }

  testWidgets('a fresh install clears level 1', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = await pumpFresh(tester);
    expect(find.byKey(const Key('lang-continue')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lang-continue')));
    await tester.pumpAndSettle();

    expect(state.progress.languageChosen, isTrue);
    expect(find.byKey(const Key('continue-play')), findsOneWidget);
    await tester.tap(find.byKey(const Key('continue-play')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('howto-got-it')), findsOneWidget);
    await tester.tap(find.byKey(const Key('howto-got-it')));
    await tester.pumpAndSettle();

    for (var id = 0; id < 80 && find.byKey(const Key('win-panel')).evaluate().isEmpty; id++) {
      final key = find.byKey(Key('item-$id'));
      if (key.evaluate().isEmpty) continue;
      await tester.tap(key);
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('win-panel')), findsOneWidget);
    expect(state.progress.starsFor(1), 3);
    expect(state.progress.unlocked, 2);

    await tester.tap(find.byKey(const Key('win-next')));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsWidgets);
  });

  testWidgets('Arabic lays out right to left and settings persist', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(
      store: MemoryProgressStore(),
      initial: const Progress(languageChosen: true, language: 'ar', howToSeen: true, unlocked: 4, stars: {1: 3, 2: 2, 3: 1}),
    );
    await tester.pumpWidget(TidyaloApp(state: state));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(HomePage))), TextDirection.rtl);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('toggle-sound')));
    await tester.pumpAndSettle();
    expect(state.progress.sound, isFalse);

    await tester.tap(find.byKey(const Key('settings-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-map')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level-node-4')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('first launch shows Remove ads and the hint button', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpFresh(tester);
    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lang-continue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('open-settings')), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Tidyalo Pro'), findsOneWidget);
    expect(find.text('Remove ads'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('continue-play')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('howto-got-it')), findsOneWidget);
    await tester.tap(find.byKey(const Key('howto-got-it')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint')), findsOneWidget);
  });

  testWidgets('rewarded hint offer is available on level 1', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(
      store: MemoryProgressStore(),
      initial: const Progress(languageChosen: true, language: 'en', howToSeen: true, freeHints: 0),
    );
    await tester.pumpWidget(TidyaloApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('continue-play')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hint')));
    await tester.pumpAndSettle();
    expect(find.text('Need a nudge?'), findsOneWidget);
    expect(find.text('Watch'), findsOneWidget);
  });
}
