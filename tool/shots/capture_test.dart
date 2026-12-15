import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidyalo/core/game.dart';
import 'package:tidyalo/main.dart';
import 'package:tidyalo/services/ads_service.dart';
import 'package:tidyalo/services/feedback.dart';
import 'package:tidyalo/state/app_state.dart';
import 'package:tidyalo/state/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render store screenshots', (tester) async {
    AudioService.instance.platformEnabled = false;
    Haptics.platformEnabled = false;
    Motion.ambient = false;
    AdsService.instance.forceHidden = true;
    await tester.runAsync(_loadFonts);

    const shots = <(String, Size, double)>[
      ('iphone_6_7', Size(1290, 2796), 3),
      ('iphone_6_5', Size(1284, 2778), 3),
    ];

    for (final shot in shots) {
      final dir = Directory('docs/store/screenshots/${shot.$1}');
      dir.createSync(recursive: true);
      final logical = Size(shot.$2.width / shot.$3, shot.$2.height / shot.$3);
      await _frame(
        tester,
        logical,
        shot.$3,
        top: shot.$1 == 'iphone_6_7' ? 59 : 47,
      );

      await _home(
        tester,
        unlocked: 18,
        stars: {for (var i = 1; i <= 16; i++) i: (i % 3) + 1},
      );
      await _save(tester, '${dir.path}/01_home.png', shot.$3);

      await tester.tap(find.byKey(const Key('open-map')));
      await tester.pumpAndSettle();
      await _save(tester, '${dir.path}/03_map.png', shot.$3);

      await _home(
        tester,
        unlocked: 80,
        stars: {for (var i = 1; i <= 40; i++) i: (i % 3) + 1},
      );
      await tester.tap(find.byKey(const Key('open-map')));
      await tester.pumpAndSettle();
      await _openNode(tester, 60);
      for (var i = 0; i < 8; i++) {
        final key = find.byKey(Key('item-$i'));
        if (key.evaluate().isEmpty) continue;
        await tester.tap(key, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      await _save(tester, '${dir.path}/02_play.png', shot.$3);

      await tester.tap(find.byType(BackButton).first);
      await tester.pumpAndSettle();
      await _openNode(tester, 1);
      for (
        var i = 0;
        i < 80 && find.byKey(const Key('win-panel')).evaluate().isEmpty;
        i++
      ) {
        final key = find.byKey(Key('item-$i'));
        if (key.evaluate().isEmpty) continue;
        await tester.tap(key, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('win-panel')), findsOneWidget);
      await _save(tester, '${dir.path}/04_cleared.png', shot.$3);

      await _home(
        tester,
        unlocked: 80,
        stars: {for (var i = 1; i <= 40; i++) i: 3},
        theme: 'dark',
      );
      await tester.tap(find.byKey(const Key('open-map')));
      await tester.pumpAndSettle();
      await _openNode(tester, 60);
      for (var i = 0; i < 6; i++) {
        final key = find.byKey(Key('item-$i'));
        if (key.evaluate().isEmpty) continue;
        await tester.tap(key, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      await _save(tester, '${dir.path}/05_play_dark.png', shot.$3);
    }
  });

  testWidgets('gameplay frames for store banners', (tester) async {
    AudioService.instance.platformEnabled = false;
    Haptics.platformEnabled = false;
    Motion.ambient = false;
    AdsService.instance.forceHidden = true;
    await tester.runAsync(_loadFonts);
    final dir = Directory('/tmp/tidy_frames');
    dir.createSync(recursive: true);
    await _frame(tester, const Size(390, 844), 3, top: 47);

    Future<void> shotLevel(int id, String name) async {
      await _home(
        tester,
        unlocked: 110,
        stars: {for (var i = 1; i <= 40; i++) i: 3},
      );
      await tester.tap(find.byKey(const Key('open-map')));
      await tester.pumpAndSettle();
      await _openNode(tester, id);
      final context = tester.element(find.byType(Image).first);
      await tester.runAsync(() async {
        await precacheImage(AssetImage('assets/art/rooms/$name.png'), context);
        await precacheImage(
          const AssetImage('assets/art/ui/plaque.png'),
          context,
        );
        await precacheImage(
          const AssetImage('assets/art/ui/tray.png'),
          context,
        );
        await precacheImage(
          const AssetImage('assets/art/ui/slot.png'),
          context,
        );
        for (final entity in Directory('assets/art/items').listSync()) {
          if (!entity.path.endsWith('.png')) continue;
          final file = entity.uri.pathSegments.last;
          await precacheImage(AssetImage('assets/art/items/$file'), context);
        }
      });
      await tester.pump();
      final level = campaignLevel(id);
      final plan = _midGamePlan(level);
      expect(plan, isNotNull, reason: '$name reaches a stocked tray');
      for (final step in plan!.prelude) {
        await tester.tap(find.byKey(Key('item-$step')), warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.byKey(Key('item-${plan.flight}')),
        warnIfMissed: false,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('tray-item-2')), findsOneWidget);
      final counts = <String, int>{};
      for (final kind in plan.tray) {
        counts[kind] = (counts[kind] ?? 0) + 1;
      }
      expect(
        counts.values.any((count) => count >= 2),
        isTrue,
        reason: '$name tray has a pair',
      );
      expect(plan.tray.length, inInclusiveRange(3, 4));
      await _save(tester, '${dir.path}/$name.png', 3);
    }

    await shotLevel(33, 'kids');
    await shotLevel(9, 'kitchen');
    await shotLevel(41, 'living');
    await shotLevel(1, 'bedroom');
  });
}

class _MidGame {
  const _MidGame(this.prelude, this.flight, this.tray);

  final List<int> prelude;
  final int flight;
  final List<String> tray;
}

bool _trayStocked(List<String> tray) {
  if (tray.length < 3 || tray.length > 4) return false;
  final counts = <String, int>{};
  for (final kind in tray) {
    counts[kind] = (counts[kind] ?? 0) + 1;
  }
  return counts.values.any((count) => count >= 2);
}

/// Parks until the tray holds 3 or 4 items with a pair, then a safe plaque flight.
_MidGame? _midGamePlan(LevelDef level) {
  final sim = Session(level);
  final prelude = <int>[];
  Item? byId(int id) => sim.layout.where((item) => item.id == id).firstOrNull;
  bool openMatch(String kind) {
    return sim.state.slots.any(
      (slot) => slot.kind == kind && slot.filled < level.capacity,
    );
  }

  bool flightKeepsTray(Item item) {
    if (!openMatch(item.kind)) return false;
    final slot = sim.state.slots.firstWhere(
      (candidate) =>
          candidate.kind == item.kind && candidate.filled < level.capacity,
    );
    final completes = slot.filled + 1 >= level.capacity;
    if (completes && sim.state.tray.contains(item.kind)) return false;
    if (completes &&
        sim.state.upcoming.isNotEmpty &&
        sim.state.tray.contains(sim.state.upcoming.first)) {
      return false;
    }
    return _trayStocked(sim.state.tray);
  }

  int safety(String kind) {
    final at = sim.state.upcoming.indexOf(kind);
    return at < 0 ? 0 : at;
  }

  bool completionSwallows(int id) {
    final item = byId(id);
    if (item == null) return true;
    final slots = sim.state.slots.where(
      (candidate) =>
          candidate.kind == item.kind && candidate.filled < level.capacity,
    );
    if (slots.isEmpty || slots.first.filled + 1 < level.capacity) return false;
    if (sim.state.upcoming.isEmpty) return sim.state.tray.isNotEmpty;
    return sim.state.tray.contains(sim.state.upcoming.first) ||
        sim.state.tray.contains(item.kind);
  }

  for (var guard = 0; guard < 40; guard++) {
    final free = Engine.freeIds(sim.layout, sim.state.remaining);
    int? safest(bool pairsOnly) {
      int? best;
      var bestScore = -1;
      for (final id in free) {
        final item = byId(id);
        if (item == null || openMatch(item.kind)) continue;
        final paired = sim.state.tray.contains(item.kind);
        if (pairsOnly != paired) continue;
        final score = safety(item.kind);
        if (score > bestScore) {
          bestScore = score;
          best = id;
        }
      }
      return best;
    }

    int? flight;
    for (final id in free) {
      final item = byId(id);
      if (item != null && flightKeepsTray(item)) {
        flight = id;
        break;
      }
    }
    if (flight != null) return _MidGame(prelude, flight, [...sim.state.tray]);

    final int? pick;
    final pairPick = sim.state.tray.length < 4 ? safest(true) : null;
    final freshPick = safest(false);
    if (pairPick != null) {
      pick = pairPick;
    } else if (freshPick != null &&
        (sim.state.tray.length < 3 || !_trayStocked(sim.state.tray))) {
      pick = freshPick;
    } else {
      int? gentle;
      int? any;
      for (final id in free) {
        final item = byId(id);
        if (item == null || !openMatch(item.kind)) continue;
        any ??= id;
        if (!completionSwallows(id)) gentle ??= id;
      }
      if (gentle != null) {
        pick = gentle;
      } else if (freshPick != null && sim.state.tray.length < 4) {
        pick = freshPick;
      } else {
        pick = any;
      }
    }
    if (pick == null) return null;
    if (sim.tap(pick) is! TapOk) return null;
    prelude.add(pick);
    if (sim.state.isClear) return null;
  }
  return null;
}

Future<void> _loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = <String, List<String>>{
    'Nunito': [
      'assets/fonts/Nunito-Regular.ttf',
      'assets/fonts/Nunito-Medium.ttf',
      'assets/fonts/Nunito-SemiBold.ttf',
      'assets/fonts/Nunito-Bold.ttf',
    ],
    'Cairo': [
      'assets/fonts/Cairo-Regular.ttf',
      'assets/fonts/Cairo-Medium.ttf',
      'assets/fonts/Cairo-SemiBold.ttf',
      'assets/fonts/Cairo-Bold.ttf',
    ],
    'Roboto': [
      'assets/fonts/Roboto-Regular.ttf',
      'assets/fonts/Roboto-Medium.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
  var dir = File(Platform.resolvedExecutable).parent;
  File? icons;
  for (var i = 0; i < 8 && icons == null; i++) {
    for (final candidate in [
      File(
        '${dir.path}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
      File(
        '${dir.path}/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
    ]) {
      if (candidate.existsSync()) icons = candidate;
    }
    dir = dir.parent;
  }
  if (icons == null) {
    throw StateError(
      'MaterialIcons font not found from ${Platform.resolvedExecutable}',
    );
  }
  final bytes = await icons.readAsBytes();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await iconLoader.load();
}

Future<void> _frame(
  WidgetTester tester,
  Size logical,
  double dpr, {
  required double top,
}) async {
  tester.view.physicalSize = Size(logical.width * dpr, logical.height * dpr);
  tester.view.devicePixelRatio = dpr;
  tester.view.padding = FakeViewPadding(top: top * dpr, bottom: 34 * dpr);
  tester.view.viewPadding = FakeViewPadding(top: top * dpr, bottom: 34 * dpr);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
}

Future<void> _home(
  WidgetTester tester, {
  required int unlocked,
  required Map<int, int> stars,
  String theme = 'system',
}) async {
  final state = AppState(
    store: MemoryProgressStore(),
    initial: Progress(
      languageChosen: true,
      language: 'en',
      howToSeen: true,
      unlocked: unlocked,
      stars: stars,
      theme: theme,
    ),
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: TidyaloApp(key: UniqueKey(), state: state),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openNode(WidgetTester tester, int id) async {
  final node = find.byKey(Key('level-node-$id'));
  for (var i = 0; i < 16 && node.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
  }
  if (node.evaluate().isEmpty) {
    for (var i = 0; i < 16 && node.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, 420));
      await tester.pumpAndSettle();
    }
  }
  expect(node, findsOneWidget);
  await tester.ensureVisible(node);
  await tester.pumpAndSettle();
  await tester.tap(node);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String path, double pixelRatio) async {
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(data!.buffer.asUint8List());
  });
}
