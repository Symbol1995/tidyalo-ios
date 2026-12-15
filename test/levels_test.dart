import 'package:flutter_test/flutter_test.dart';
import 'package:tidyalo/core/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('campaign has 110 solvable rooms and a rising curve', () {
    expect(levelCount, greaterThanOrEqualTo(100));
    var previous = 0;
    for (var id = 1; id <= levelCount; id++) {
      final level = campaignLevel(id);
      expect(
        level.items.length,
        specFor(id).cats * LevelDef.boxSize,
        reason: 'level $id size',
      );
      expect(
        level.items.length,
        greaterThanOrEqualTo(previous),
        reason: 'level $id curve',
      );
      previous = level.items.length;
      expect(level.queue.length, specFor(id).cats);
      expect(level.solution.length, level.items.length);
      expect(
        level.scenery.length + level.items.length,
        inInclusiveRange(60, 140),
        reason: 'mound $id',
      );
      expect(level.activeSlots, inInclusiveRange(3, 4), reason: 'plaques $id');
      final free = Engine.freeIds(level.items, {
        for (final item in level.items) item.id,
      });
      expect(free.length, inInclusiveRange(1, 4), reason: 'crest $id');
      expect(Engine.replay(level), isTrue, reason: 'recorded solution $id');
      final found = Engine.solve(level);
      expect(found, isNotNull, reason: 'solver $id');
      expect(
        Engine.replay(level, order: found),
        isTrue,
        reason: 'solver replay $id',
      );
    }
    expect(campaignLevel(1).items.length, greaterThanOrEqualTo(20));
    expect(campaignLevel(levelCount).items.length, inInclusiveRange(40, 60));
    final kinds = roomKinds.values.expand((list) => list).toSet();
    expect(kinds.length, greaterThanOrEqualTo(40));
  });

  test('daily rooms are stable and solvable', () {
    final start = DateTime(2026, 12, 1);
    for (var i = 0; i < 30; i++) {
      final day = start.add(Duration(days: i));
      final level = dailyLevel(day);
      final again = dailyLevel(day);
      expect(
        again.items.map((item) => item.kind).toList(),
        level.items.map((item) => item.kind).toList(),
      );
      expect(Engine.replay(level), isTrue, reason: dailyKey(day));
      expect(
        Engine.solve(level),
        isNotNull,
        reason: 'daily solver ${dailyKey(day)}',
      );
    }
  });

  test('shuffle keeps a winning line', () {
    final level = campaignLevel(40);
    final session = Session(level);
    session.shuffle(Rng(99));
    expect(Engine.solve(level, items: session.layout), isNotNull);
  });
}
